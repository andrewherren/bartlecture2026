# Standalone Companion Replication Script
# Covers Supervised BART, Zero-Weight Prior Draws, Causal Forest vs. Warm-Start BCF,
# 5-Fold Cross-Fitted AIPW + BART, CART + GAM Summarization, and Appendix Extensions

Sys.setenv(
  OMP_NUM_THREADS = "1",
  VECLIB_MAXIMUM_THREADS = "1",
  OPENBLAS_NUM_THREADS = "1"
)
stopifnot(utils::packageVersion("stochtree") >= "0.4.6")

# 1. Synthetic Voter-Mobilization Precinct DGP (N = 250, p = 10, seed = 20261201)
set.seed(20261201L)
n <- 250L
p <- 10L
Sigma <- outer(seq_len(p), seq_len(p), function(k, l) 0.25^abs(k - l))
X <- stats::pnorm(matrix(stats::rnorm(n * p), n, p) %*% chol(Sigma))
colnames(X) <- paste0("X", seq_len(p))

mu <- 1.6 * sin(pi * X[, 2L]) + 2.0 * (X[, 3L] - 0.5)^2 +
      1.2 * (X[, 2L] - 0.5) * (X[, 4L] - 0.5) + 0.6 * X[, 4L] + 0.3 * X[, 1L]
lin_e <- 1.5 * (sin(pi * X[, 2L]) - 0.64) +
         2.4 * ((X[, 3L] - 0.5)^2 - 0.083) +
         1.2 * (X[, 2L] - 0.5) * (X[, 4L] - 0.5) + 0.6 * (X[, 4L] - 0.5)
e <- 0.15 + 0.70 * stats::plogis(lin_e)
tau <- 0.50 + 1.10 * stats::plogis(6 * (X[, 1L] - 0.5)) - 0.80 * (X[, 3L] - 0.5)
ate_true <- mean(tau)
Z <- stats::rbinom(n, 1L, e)
y <- mu + tau * Z + stats::rnorm(n, 0, 0.45)

set.seed(20261201L)
fold_id <- sample(rep(1:5, length.out = nrow(X)))

fit_prop <- stochtree::bart(
  X_train = X, y_train = Z,
  num_gfr = 10, num_burnin = 100, num_mcmc = 200,
  general_params = list(
    outcome_model = stochtree::OutcomeModel(outcome = "binary", link = "probit"),
    sample_sigma2_global = FALSE, random_seed = 20261201L, num_threads = 1L
  )
)
e_hat <- pmin(pmax(as.numeric(
  predict(fit_prop, X = X, type = "mean", terms = "y_hat", scale = "probability")
), 0.02), 0.98)

# 2. Zero-Weight Implied Prior Simulation in stochtree::bart()
# region prior-predictive
p_f <- list(num_trees = 200, alpha = 0.95, beta = 2,
  sample_sigma2_leaf = FALSE, sigma2_leaf_init = 1 / 200)
gp0 <- list(standardize = FALSE,
  sample_sigma2_global = FALSE, sigma2_global_init = 1,
  random_seed = 20261201L, num_threads = 1L)
fit_pr <- stochtree::bart(
  X_train = X, y_train = y,
  observation_weights = rep(0, nrow(X)),
  num_gfr = 0, num_burnin = 100, num_mcmc = 300,
  mean_forest_params = p_f, general_params = gp0
)
f_pr <- predict(fit_pr, X = X, type = "posterior",
                terms = "y_hat")
# endregion prior-predictive

# 2b. Worked Nonlinear Regression Example in stochtree::bart()
set.seed(20261205L)
X_tr <- matrix(stats::runif(200L * 5L), ncol = 5L)
X_te <- matrix(stats::runif(100L * 5L), ncol = 5L)
colnames(X_tr) <- colnames(X_te) <- paste0("X", 1:5)
f_fn <- function(M) 1.4 * sin(2 * pi * M[, 1L]) + 0.8 * (M[, 2L] - 0.5)^2
y_tr <- f_fn(X_tr) + stats::rnorm(200L, 0, 0.30)

# region fit-bart-demo
fit_reg <- stochtree::bart(
  X_train = X_tr, y_train = y_tr,
  num_gfr = 10, num_burnin = 100, num_mcmc = 500,
  general_params = list(
    random_seed = 20261205L, num_threads = 1L
  )
)
f_draws <- predict(
  fit_reg, X = X_te, type = "posterior", terms = "y_hat"
)
f_hat <- rowMeans(f_draws)
f_ci <- apply(f_draws, 1, quantile, c(0.025, 0.975))
# endregion fit-bart-demo

# 3. Warm-Start Bayesian Causal Forest
# region fit-bcf
fit_bcf <- stochtree::bcf(
  X_train = X, Z_train = Z, y_train = y,
  propensity_train = e_hat,
  num_gfr = 10, num_burnin = 200, num_mcmc = 1000,
  general_params = list(
    random_seed = 20261201L, num_threads = 1L
  )
)
tau_draws <- predict(
  fit_bcf, X = X, Z = Z, propensity = e_hat,
  type = "posterior", terms = "tau"
)
tau_bar <- rowMeans(tau_draws)
tau_ci <- apply(tau_draws, 1, quantile, c(0.025, 0.975))
# endregion fit-bcf

# 4. 5-Fold Cross-Fitted AIPW with Out-of-the-Box BART Base Learners
e_oof <- mu0 <- mu1 <- numeric(nrow(X))
m50 <- list(num_trees = 50); m100 <- list(num_trees = 100)
gp <- list(random_seed = 20261201L, num_threads = 1L)
pr_z <- c(gp, list(sample_sigma2_global = FALSE,
  outcome_model = stochtree::OutcomeModel("binary", "probit")))

# region aipw-bart
for (k in 1:5) {
  tr <- fold_id != k; te <- fold_id == k
  fz <- stochtree::bart(X[tr, ], Z[tr], num_gfr = 10,
    num_burnin = 100, num_mcmc = 200,
    mean_forest_params = m50, general_params = pr_z)
  e_all <- predict(fz, X, type = "mean",
                   terms = "y_hat", scale = "probability")
  e_oof[te] <- pmin(pmax(e_all[te], 0.02), 0.98)
  fy <- stochtree::bart(cbind(X[tr, ], e = e_all[tr], Z = Z[tr]),
    y[tr], num_gfr = 10, num_burnin = 100, num_mcmc = 200,
    mean_forest_params = m100, general_params = gp)
  mu0[te] <- predict(fy, cbind(X[te, ], e = e_all[te], Z = 0),
                     type = "mean", terms = "y_hat")
  mu1[te] <- predict(fy, cbind(X[te, ], e = e_all[te], Z = 1),
                     type = "mean", terms = "y_hat")
}
psi <- mu1 - mu0 + Z * (y - mu1) / e_oof -
       (1 - Z) * (y - mu0) / (1 - e_oof)
ate_aipw <- mean(psi)
se_aipw <- stats::sd(psi) / sqrt(nrow(X))
# endregion aipw-bart

# 5. Discrete CART Subgroup Posterior Summarization
# region posterior-summary-cart
tr2 <- rpart::rpart(
  tau_bar ~ ., data = as.data.frame(X),
  control = rpart::rpart.control(
    maxdepth = 2, cp = 0, minbucket = 12L
  )
)
grp <- match(tr2$where, sort(unique(tr2$where)))
leaf_draws <- rowsum(tau_draws, grp) / tabulate(grp)
gamma_draws <- leaf_draws[grp, ]
sst <- colSums(sweep(tau_draws, 2, colMeans(tau_draws))^2)
r2_draws <- 1 - colSums((tau_draws - gamma_draws)^2) / sst
ord <- order(rowMeans(leaf_draws))
pr_hi_lo <- mean(leaf_draws[tail(ord, 1), ] >
                 leaf_draws[ord[1], ])
# endregion posterior-summary-cart

# 6. Continuous Additive GAM Posterior Summarization
# region posterior-summary-gam
g_fit <- mgcv::gam(
  tau_bar ~ s(X1, k = 6) + s(X2, k = 6) +
            s(X3, k = 6) + s(X4, k = 6),
  data = as.data.frame(X), method = "REML"
)
Lp <- predict(g_fit, type = "lpmatrix")
V_unscaled <- vcov(g_fit) / g_fit$sig2
coef_draws <- (V_unscaled %*% t(Lp)) %*% tau_draws
gamma_gam <- Lp %*% coef_draws
sst <- colSums(sweep(tau_draws, 2, colMeans(tau_draws))^2)
r2_gam <- 1 - colSums((tau_draws - gamma_gam)^2) / sst
# endregion posterior-summary-gam

# Single-sample Generalized Random Forest (grf) baseline for comparison
cf_fit <- grf::causal_forest(X, y, Z, num.trees = 2000, seed = 20261201L)
cf_pred <- predict(cf_fit, estimate.variance = TRUE)
cf_tau <- as.numeric(cf_pred$predictions)
cf_se <- sqrt(as.numeric(cf_pred$variance.estimates))
cf_ci <- rbind(cf_tau - 1.96 * cf_se, cf_tau + 1.96 * cf_se)

# 7. Appendix A3-A4: Hierarchical Random Effects in BCF (25 Unequal-Size Groups)
set.seed(20261201L)
n_cl <- 300L; n_states <- 25L
w_raw <- stats::rgamma(n_states, shape = 1.6, rate = 1)
extra <- as.integer(stats::rmultinom(1L, size = n_cl - 5L * n_states, prob = w_raw))
while (any(extra > 20L)) {
  over <- sum(pmax(extra - 20L, 0L)); extra <- pmin(extra, 20L); free <- which(extra < 20L)
  extra[free] <- extra[free] + as.integer(stats::rmultinom(1L, size = over, prob = w_raw[free]))
}
n_j <- 5L + extra
state_id <- rep(seq_len(n_states), times = n_j)
X_cl <- stats::pnorm(matrix(stats::rnorm(n_cl * p), n_cl, p) %*% chol(Sigma))
colnames(X_cl) <- paste0("X", seq_len(p))
b0_st <- stats::rnorm(n_states, 0, 0.35); b1_st <- stats::rnorm(n_states, 0, 0.30)
mu_cl <- 1.6 * sin(pi * X_cl[, 2L]) + 2.0 * (X_cl[, 3L] - 0.5)^2 +
         1.2 * (X_cl[, 2L] - 0.5) * (X_cl[, 4L] - 0.5) + 0.6 * X_cl[, 4L] + 0.3 * X_cl[, 1L]
e_cl <- 0.15 + 0.70 * stats::plogis(
  1.5 * (sin(pi * X_cl[, 2L]) - 0.64) + 2.4 * ((X_cl[, 3L] - 0.5)^2 - 0.083) +
  1.2 * (X_cl[, 2L] - 0.5) * (X_cl[, 4L] - 0.5) + 0.6 * (X_cl[, 4L] - 0.5)
)
tau_unit_cl <- 0.50 + 1.10 * stats::plogis(6 * (X_cl[, 1L] - 0.5)) -
               0.80 * (X_cl[, 3L] - 0.5) + b1_st[state_id]
tau_state_true <- as.numeric(tapply(tau_unit_cl, state_id, mean))
Z_cl <- stats::rbinom(n_cl, 1L, e_cl)
y_cl <- b0_st[state_id] + mu_cl + tau_unit_cl * Z_cl + stats::rnorm(n_cl, 0, 0.45)

fit_prop_cl <- stochtree::bart(
  X_train = X_cl, y_train = Z_cl, num_gfr = 10, num_burnin = 100, num_mcmc = 200,
  general_params = pr_z
)
e_hat_cl <- pmin(pmax(as.numeric(
  predict(fit_prop_cl, X = X_cl, type = "mean", terms = "y_hat", scale = "probability")
), 0.02), 0.98)

# region multilevel-bcf-appendix
bcf_rfx <- stochtree::bcf(
  X_train = X_cl, Z_train = Z_cl, y_train = y_cl,
  propensity_train = e_hat_cl, rfx_group_ids_train = state_id,
  random_effects_params = list(
    model_spec = "intercept_plus_treatment"
  ),
  num_gfr = 10, num_burnin = 200, num_mcmc = 1000,
  general_params = list(random_seed = 20261201L, num_threads = 1L)
)
cate_draws <- predict(
  bcf_rfx, X = X_cl, Z = Z_cl, propensity = e_hat_cl,
  rfx_group_ids = state_id, type = "posterior", terms = "cate"
)
state_draws <- rowsum(cate_draws, state_id) / n_j
# endregion multilevel-bcf-appendix
rmse_rfx <- sqrt(mean((rowMeans(state_draws) - tau_state_true)^2))

# 8. Appendix A5: Observation & Cell-Size Precision Weights
set.seed(20261201L)
n_voters <- round(stats::runif(nrow(X), 50, 800))
w_precinct <- n_voters / mean(n_voters)
y_cell_avg <- mu + tau * Z + stats::rnorm(nrow(X), 0, 0.45 / sqrt(w_precinct))

# region obs-weights-appendix
# Precision / cell-size weights: eps_i ~ N(0, sigma^2 / w_i)
fit_wt <- stochtree::bcf(
  X_train = X, Z_train = Z, y_train = y_cell_avg,
  propensity_train = e_hat,
  observation_weights = w_precinct,
  num_gfr = 10, num_burnin = 100, num_mcmc = 500,
  general_params = list(
    random_seed = 20261201L, num_threads = 1L
  )
)
tau_wt <- predict(fit_wt, X, Z, e_hat, terms = "tau")
# endregion obs-weights-appendix

# 9. Appendix A6: Heteroskedastic Variance Forests
set.seed(20261202L)
n_h <- 300L
X_h <- matrix(stats::runif(n_h * 5L), n_h, 5L)
colnames(X_h) <- paste0("X", 1:5)
sigma_true_h <- 0.15 + 1.10 * stats::plogis(8 * (X_h[, 1L] - 0.55))
y_h <- 1.2 * sin(2 * pi * X_h[, 1L]) + stats::rnorm(n_h, 0, sigma_true_h)

# region heteroskedastic-appendix
# Log-linear variance forest for sigma^2(X_i)
fit_het <- stochtree::bart(
  X_train = X_h, y_train = y_h,
  num_gfr = 10, num_burnin = 100, num_mcmc = 500,
  variance_forest_params = list(num_trees = 50),
  general_params = list(
    sample_sigma2_global = FALSE,
    random_seed = 20261202L, num_threads = 1L
  )
)
pred_het <- predict(
  fit_het, X = X_h, type = "posterior",
  terms = c("y_hat", "variance_forest")
)
# endregion heteroskedastic-appendix

cat(sprintf(
  paste0(
    "Prior SD(f): %.2f\n",
    "Single-sample CATE  — BCF RMSE: %.3f (95%% CI in-bounds: %.1f%%) | GRF RMSE: %.3f (%.1f%%)\n",
    "5-Fold AIPW + BART  — ATE: %.3f (SE %.3f, true %.3f)\n",
    "Posterior Summaries — Depth-2 CART R2: %.2f (Pr[top > bottom] = %.3f) | Additive GAM R2: %.2f\n",
    "Appendix Extensions — Multilevel BCF group RMSE: %.3f | Weighted BCF RMSE: %.3f\n"
  ),
  stats::sd(f_pr),
  sqrt(mean((tau_bar - tau)^2)), 100 * mean(tau >= tau_ci[1, ] & tau <= tau_ci[2, ]),
  sqrt(mean((cf_tau - tau)^2)), 100 * mean(tau >= cf_ci[1, ] & tau <= cf_ci[2, ]),
  ate_aipw, se_aipw, ate_true,
  stats::median(r2_draws), pr_hi_lo, stats::median(r2_gam),
  rmse_rfx, sqrt(mean((rowMeans(tau_wt) - tau)^2))
))
