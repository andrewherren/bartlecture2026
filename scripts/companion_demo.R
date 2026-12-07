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

# 10. Repeated-Sample Monte Carlo Simulation Studies (Slides 21, 25, & 27)
# Set RUN_MONTE_CARLO=false in the environment to skip the multi-minute 200-rep loop
RUN_MONTE_CARLO <- identical(tolower(Sys.getenv("RUN_MONTE_CARLO", "true")), "true")

simulate_precinct_mc <- function(n = 250L, p = 10L, seed = 20261201L) {
  set.seed(seed)
  S <- outer(seq_len(p), seq_len(p), function(k, l) 0.25^abs(k - l))
  X_mc <- stats::pnorm(matrix(stats::rnorm(n * p), n, p) %*% chol(S))
  colnames(X_mc) <- paste0("X", seq_len(p))
  mu_mc <- 1.6 * sin(pi * X_mc[, 2L]) + 2.0 * (X_mc[, 3L] - 0.5)^2 +
           1.2 * (X_mc[, 2L] - 0.5) * (X_mc[, 4L] - 0.5) + 0.6 * X_mc[, 4L] + 0.3 * X_mc[, 1L]
  lin_mc <- 1.5 * (sin(pi * X_mc[, 2L]) - 0.64) + 2.4 * ((X_mc[, 3L] - 0.5)^2 - 0.083) +
            1.2 * (X_mc[, 2L] - 0.5) * (X_mc[, 4L] - 0.5) + 0.6 * (X_mc[, 4L] - 0.5)
  e_mc <- 0.15 + 0.70 * stats::plogis(lin_mc)
  tau_mc <- 0.50 + 1.10 * stats::plogis(6 * (X_mc[, 1L] - 0.5)) - 0.80 * (X_mc[, 3L] - 0.5)
  Z_mc <- stats::rbinom(n, 1L, e_mc)
  y_mc <- mu_mc + tau_mc * Z_mc + stats::rnorm(n, 0, 0.45)
  list(X = X_mc, Z = Z_mc, y = y_mc, mu = mu_mc, e = e_mc, tau = tau_mc, ate = mean(tau_mc))
}

if (RUN_MONTE_CARLO) {
  R_reps <- as.integer(Sys.getenv("BART_BENCH_REPS", "200"))
  warmstart_reps <- min(R_reps, as.integer(Sys.getenv("BART_WARMSTART_REPS", "50")))
  n_workers <- min(8L, parallel::detectCores(logical = FALSE))

  cat(sprintf(
    "\nRunning %d-replication Monte Carlo studies across %d cores (set RUN_MONTE_CARLO=false to skip)...\n",
    R_reps, n_workers
  ))

  run_one_rep <- function(r) {
    Sys.setenv(OMP_NUM_THREADS = "1", VECLIB_MAXIMUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1")
    rep_seed <- 20261200L + as.integer(r)
    d <- simulate_precinct_mc(n = 250L, p = 10L, seed = rep_seed)
    X_r <- d$X; Z_r <- d$Z; y_r <- d$y
    mu_r <- d$mu; e_r <- d$e; tau_r <- d$tau; ate_r <- d$ate
    n_r <- nrow(X_r)

    # A. Slide 21: Honest Causal Forest (grf) vs. Bayesian Causal Forest (stochtree::bcf)
    fit_p <- stochtree::bart(
      X_train = X_r, y_train = Z_r, num_gfr = 10, num_burnin = 100, num_mcmc = 200,
      general_params = list(
        outcome_model = stochtree::OutcomeModel(outcome = "binary", link = "probit"),
        sample_sigma2_global = FALSE, random_seed = rep_seed, num_threads = 1L
      )
    )
    eh <- pmin(pmax(as.numeric(
      predict(fit_p, X = X_r, type = "mean", terms = "y_hat", scale = "probability")
    ), 0.02), 0.98)

    grf_f <- grf::causal_forest(X_r, y_r, Z_r, num.trees = 2000, seed = rep_seed, num.threads = 1L)
    grf_p <- predict(grf_f, estimate.variance = TRUE, num.threads = 1L)
    grf_hat <- as.numeric(grf_p$predictions)
    grf_se <- sqrt(pmax(as.numeric(grf_p$variance.estimates), 0))
    z975 <- stats::qnorm(0.975)
    grf_ate <- grf::average_treatment_effect(grf_f)
    grf_ate_est <- unname(grf_ate[["estimate"]])
    grf_ate_se <- unname(grf_ate[["std.err"]])

    bcf_f <- stochtree::bcf(
      X_train = X_r, Z_train = Z_r, y_train = y_r, propensity_train = eh,
      num_gfr = 10, num_burnin = 200, num_mcmc = 1000,
      general_params = list(random_seed = rep_seed, num_threads = 1L)
    )
    t_draws <- predict(bcf_f, X = X_r, Z = Z_r, propensity = eh, type = "posterior", terms = "tau")
    bcf_hat <- rowMeans(t_draws)
    bcf_ci_r <- apply(t_draws, 1L, stats::quantile, probs = c(0.025, 0.975), names = FALSE)
    bcf_ate_d <- colMeans(t_draws)
    bcf_ate_ci <- stats::quantile(bcf_ate_d, probs = c(0.025, 0.975), names = FALSE)

    # B. Slide 25: Warm-Start vs. Cold-Start vs. Pure XBCF (replications 1..warmstart_reps)
    warm_out <- NULL
    if (r <= warmstart_reps) {
      eval_bcf_mode <- function(n_gfr, n_burn, n_mcmc) {
        t0 <- proc.time()[["elapsed"]]
        fm <- stochtree::bcf(
          X_train = X_r, Z_train = Z_r, y_train = y_r, propensity_train = eh,
          num_gfr = n_gfr, num_burnin = n_burn, num_mcmc = n_mcmc,
          general_params = list(random_seed = rep_seed, num_threads = 1L)
        )
        elapsed <- proc.time()[["elapsed"]] - t0
        dm <- predict(fm, X = X_r, Z = Z_r, propensity = eh, type = "posterior", terms = "tau")
        hm <- rowMeans(dm)
        cm <- apply(dm, 1L, stats::quantile, probs = c(0.025, 0.975), names = FALSE)
        ad <- colMeans(dm)
        aci <- stats::quantile(ad, probs = c(0.025, 0.975), names = FALSE)
        list(
          runtime_sec = elapsed,
          ate_est = mean(ad),
          ate_cov = as.numeric(ate_r >= aci[1L] & ate_r <= aci[2L]),
          cate_rmse = sqrt(mean((hm - tau_r)^2)),
          cate_cov95 = mean(tau_r >= cm[1L, ] & tau_r <= cm[2L, ])
        )
      }
      warm_out <- list(
        bcf_cold = eval_bcf_mode(0, 1000, 1000),
        bcf_xbart_only = eval_bcf_mode(10, 0, 0),
        bcf_warmstart = eval_bcf_mode(10, 100, 500)
      )
    }

    # C. Slide 27: 5-Fold Cross-Fitted AIPW across LASSO, Honest RF, and BART
    set.seed(rep_seed)
    f_id <- sample(rep(1:5, length.out = n_r))
    e_las <- m0_las <- m1_las <- numeric(n_r)
    e_rf  <- m0_rf  <- m1_rf  <- numeric(n_r)
    e_bt  <- m0_bt  <- m1_bt  <- numeric(n_r)

    for (k in 1:5) {
      tr <- f_id != k; te <- f_id == k
      tr0 <- tr & (Z_r == 0L); tr1 <- tr & (Z_r == 1L)

      set.seed(rep_seed + k)
      cv_z <- glmnet::cv.glmnet(X_r[tr, , drop = FALSE], Z_r[tr], family = "binomial")
      e_las[te] <- as.numeric(stats::predict(cv_z, newx = X_r[te, , drop = FALSE], s = "lambda.min", type = "response"))
      cv_y0 <- glmnet::cv.glmnet(X_r[tr0, , drop = FALSE], y_r[tr0], family = "gaussian")
      m0_las[te] <- as.numeric(stats::predict(cv_y0, newx = X_r[te, , drop = FALSE], s = "lambda.min"))
      cv_y1 <- glmnet::cv.glmnet(X_r[tr1, , drop = FALSE], y_r[tr1], family = "gaussian")
      m1_las[te] <- as.numeric(stats::predict(cv_y1, newx = X_r[te, , drop = FALSE], s = "lambda.min"))

      rf_z <- grf::regression_forest(X_r[tr, , drop = FALSE], Z_r[tr], num.trees = 2000, seed = rep_seed, num.threads = 1L)
      e_rf[te] <- as.numeric(predict(rf_z, newdata = X_r[te, , drop = FALSE], num.threads = 1L)$predictions)
      rf_y0 <- grf::regression_forest(X_r[tr0, , drop = FALSE], y_r[tr0], num.trees = 2000, seed = rep_seed, num.threads = 1L)
      m0_rf[te] <- as.numeric(predict(rf_y0, newdata = X_r[te, , drop = FALSE], num.threads = 1L)$predictions)
      rf_y1 <- grf::regression_forest(X_r[tr1, , drop = FALSE], y_r[tr1], num.trees = 2000, seed = rep_seed, num.threads = 1L)
      m1_rf[te] <- as.numeric(predict(rf_y1, newdata = X_r[te, , drop = FALSE], num.threads = 1L)$predictions)

      bt_z <- stochtree::bart(
        X_train = X_r[tr, , drop = FALSE], y_train = Z_r[tr],
        num_gfr = 10, num_burnin = 100, num_mcmc = 200,
        mean_forest_params = list(num_trees = 50),
        general_params = list(
          outcome_model = stochtree::OutcomeModel(outcome = "binary", link = "probit"),
          sample_sigma2_global = FALSE, random_seed = rep_seed, num_threads = 1L
        )
      )
      e_all_bt <- as.numeric(predict(bt_z, X = X_r, type = "mean", terms = "y_hat", scale = "probability"))
      e_bt[te] <- e_all_bt[te]

      bt_y <- stochtree::bart(
        X_train = cbind(X_r[tr, , drop = FALSE], e = e_all_bt[tr], Z = Z_r[tr]),
        y_train = y_r[tr],
        num_gfr = 10, num_burnin = 100, num_mcmc = 200,
        mean_forest_params = list(num_trees = 100),
        general_params = list(random_seed = rep_seed, num_threads = 1L)
      )
      m0_bt[te] <- as.numeric(predict(
        bt_y, X = cbind(X_r[te, , drop = FALSE], e = e_all_bt[te], Z = 0), type = "mean", terms = "y_hat"
      ))
      m1_bt[te] <- as.numeric(predict(
        bt_y, X = cbind(X_r[te, , drop = FALSE], e = e_all_bt[te], Z = 1), type = "mean", terms = "y_hat"
      ))
    }

    score_aipw <- function(eh_v, m0, m1) {
      eh_c <- pmin(pmax(eh_v, 0.02), 0.98)
      psi_v <- m1 - m0 + Z_r * (y_r - m1) / eh_c - (1 - Z_r) * (y_r - m0) / (1 - eh_c)
      est <- mean(psi_v)
      se <- stats::sd(psi_v) / sqrt(n_r)
      tcrit <- stats::qt(0.975, df = n_r - 1L)
      mu_obs_true <- mu_r + Z_r * tau_r
      mu_obs_hat <- ifelse(Z_r == 1L, m1, m0)
      list(
        est = est,
        covered = as.numeric(ate_r >= (est - tcrit * se) & ate_r <= (est + tcrit * se)),
        outcome_rmse = sqrt(mean((mu_obs_hat - mu_obs_true)^2)),
        propensity_rmse = sqrt(mean((eh_c - e_r)^2))
      )
    }

    list(
      ate = ate_r,
      s21 = list(
        grf = list(
          ate_est = grf_ate_est,
          ate_cov = as.numeric(ate_r >= (grf_ate_est - z975 * grf_ate_se) & ate_r <= (grf_ate_est + z975 * grf_ate_se)),
          cate_rmse = sqrt(mean((grf_hat - tau_r)^2)),
          cate_cov95 = mean(tau_r >= (grf_hat - z975 * grf_se) & tau_r <= (grf_hat + z975 * grf_se))
        ),
        bcf = list(
          ate_est = mean(bcf_ate_d),
          ate_cov = as.numeric(ate_r >= bcf_ate_ci[1L] & ate_r <= bcf_ate_ci[2L]),
          cate_rmse = sqrt(mean((bcf_hat - tau_r)^2)),
          cate_cov95 = mean(tau_r >= bcf_ci_r[1L, ] & tau_r <= bcf_ci_r[2L, ])
        )
      ),
      s25 = warm_out,
      s27 = list(
        lasso = score_aipw(e_las, m0_las, m1_las),
        rf    = score_aipw(e_rf, m0_rf, m1_rf),
        bart  = score_aipw(e_bt, m0_bt, m1_bt)
      )
    )
  }

  if (.Platform$OS.type == "unix") {
    mc_res <- parallel::mclapply(seq_len(R_reps), run_one_rep, mc.cores = n_workers, mc.preschedule = TRUE)
  } else {
    cl <- parallel::makePSOCKcluster(n_workers)
    on.exit(parallel::stopCluster(cl), add = TRUE)
    parallel::clusterExport(cl, c("simulate_precinct_mc", "warmstart_reps", "run_one_rep"), envir = environment())
    mc_res <- parallel::parLapplyLB(cl, seq_len(R_reps), run_one_rep)
  }

  ates <- vapply(mc_res, function(x) x$ate, numeric(1L))
  fmt_s21 <- function(lbl, key) {
    ests <- vapply(mc_res, function(x) x$s21[[key]]$ate_est, numeric(1L))
    sprintf(
      "  %-22s  ATE RMSE: %.3f | ATE Cov: %5.1f%% | CATE RMSE: %.3f | CATE Cov: %5.1f%%\n",
      lbl, sqrt(mean((ests - ates)^2)),
      100 * mean(vapply(mc_res, function(x) x$s21[[key]]$ate_cov, numeric(1L))),
      mean(vapply(mc_res, function(x) x$s21[[key]]$cate_rmse, numeric(1L))),
      100 * mean(vapply(mc_res, function(x) x$s21[[key]]$cate_cov95, numeric(1L)))
    )
  }
  sub_w <- mc_res[seq_len(warmstart_reps)]
  fmt_s25 <- function(lbl, key) {
    sprintf(
      "  %-22s  Runtime: %5.2fs | ATE Cov: %5.1f%% | CATE RMSE: %.3f | CATE Cov: %5.1f%%\n",
      lbl, mean(vapply(sub_w, function(x) x$s25[[key]]$runtime_sec, numeric(1L))),
      100 * mean(vapply(sub_w, function(x) x$s25[[key]]$ate_cov, numeric(1L))),
      mean(vapply(sub_w, function(x) x$s25[[key]]$cate_rmse, numeric(1L))),
      100 * mean(vapply(sub_w, function(x) x$s25[[key]]$cate_cov95, numeric(1L)))
    )
  }
  fmt_s27 <- function(lbl, key) {
    ests <- vapply(mc_res, function(x) x$s27[[key]]$est, numeric(1L))
    sprintf(
      "  %-22s  mu_Z RMSE: %.3f | e RMSE: %.3f | ATE RMSE: %.3f | ATE Cov: %5.1f%%\n",
      lbl, mean(vapply(mc_res, function(x) x$s27[[key]]$outcome_rmse, numeric(1L))),
      mean(vapply(mc_res, function(x) x$s27[[key]]$propensity_rmse, numeric(1L))),
      sqrt(mean((ests - ates)^2)),
      100 * mean(vapply(mc_res, function(x) x$s27[[key]]$covered, numeric(1L)))
    )
  }

  cat(paste0(
    "\n=== Slide 21: Finite-Sample ATE & CATE Calibration (", R_reps, " reps, N = 250) ===\n",
    fmt_s21("grf::causal_forest", "grf"),
    fmt_s21("stochtree::bcf", "bcf"),
    "\n=== Slide 25: Warm-Start vs. Cold-Start BCF (", warmstart_reps, " reps, N = 250) ===\n",
    fmt_s25("Cold-Start (0/1000)", "bcf_cold"),
    fmt_s25("Pure XBCF (10/0)", "bcf_xbart_only"),
    fmt_s25("Warm-Start (10/500)", "bcf_warmstart"),
    "\n=== Slide 27: 5-Fold Cross-Fitted AIPW (", R_reps, " reps, N = 250) ===\n",
    fmt_s27("Lasso (cv.glmnet)", "lasso"),
    fmt_s27("Honest RF (grf)", "rf"),
    fmt_s27("BART (stochtree)", "bart")
  ))
}
