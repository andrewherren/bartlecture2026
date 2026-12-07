# Bayesian Additive Regression Trees for Prediction and Causal Inference

Slidev lecture deck, PDF slides, and companion R script for guest lecture in *Machine Learning and Artificial Intelligence for the Social Sciences* at Columbia University.

- **Web Slides (GitHub Pages):** [andrewherren.github.io/bartlecture2026](https://andrewherren.github.io/bartlecture2026/)
- **Presenter Console (Notes & Timer):** [andrewherren.github.io/bartlecture2026/presenter/](https://andrewherren.github.io/bartlecture2026/presenter/)
- **Offline Vector PDF:** [`bartlecture2026.pdf`](./bartlecture2026.pdf)
- **`stochtree` Documentation:** [stochtree.ai](https://stochtree.ai) · [`StochasticTree/stochtree`](https://github.com/StochasticTree/stochtree)

---

## Running the Companion R Script

[`scripts/companion_demo.R`](./scripts/companion_demo.R) is a single self-contained R script (~15 seconds runtime) containing every code snippet and model fit shown in the main lecture and appendix:

1. Supervised nonlinear regression & uncertainty quantification in `stochtree::bart()`
2. Prior predictive checks via zero-weight `bart()` (`observation_weights = rep(0, n)`)
3. Synthetic precinct voter-mobilization DGP ($N = 250$, $p = 10$ correlated covariates)
4. Warm-start Bayesian Causal Forests (`num_gfr = 10`, `num_mcmc = 1000`) vs. `grf::causal_forest()`
5. 5-fold cross-fitted AIPW with `stochtree::bart()` nuisance models
6. Posterior summarization via depth-2 CART (`rpart`) and additive splines (`mgcv`)
7. Appendix extensions: hierarchical random effects (`rfx_group_ids_train`), cell-size precision weights (`observation_weights`), and heteroskedastic variance forests (`variance_forest_params`)

### Prerequisites

Install `stochtree` (`>= 0.4.6`) and companion CRAN packages:

```r
# Latest development version from GitHub (r-dev branch)
remotes::install_github("StochasticTree/stochtree", ref = "r-dev")

# Or precompiled macOS / Windows binaries via R-universe (no C++ / gfortran toolchain needed)
install.packages(
  "stochtree",
  repos = c("https://stochastictree.r-universe.dev", "https://cloud.r-project.org")
)

# Companion packages used in the walkthrough
install.packages(c("grf", "rpart", "mgcv"))
```

Run the companion script:

```bash
Rscript scripts/companion_demo.R
```

---

## Building or Viewing the Slidev Deck Locally

Requires Node.js `>= 20` (all vector figures and Monte Carlo summary tables are pre-rendered in `public/figures/` and `data/`, so building the slides does not require R):

```bash
npm ci
npm run dev      # Opens live dev server at http://localhost:3031
npm run build    # Builds static bundle into dist/
npm run preview  # Previews built static bundle at http://localhost:4173/bartlecture2026/
npm run export   # Exports vector PDF to bartlecture2026.pdf
```
