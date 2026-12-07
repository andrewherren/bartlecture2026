---
theme: default
title: Bayesian Additive Regression Trees for Prediction and Causal Inference
colorSchema: light
routerMode: hash
aspectRatio: 16/9
canvasWidth: 980
monaco: false
favicon: /favicon.svg
fonts:
  provider: none
  sans: Avenir Next
  serif: Charter
  mono: Menlo
---

<!-- Slide 1 -->
<div class="flex flex-col justify-center h-full max-w-4xl mx-auto space-y-6 pt-2">
<div>
<div class="eyebrow">Columbia University · Machine Learning and Artificial Intelligence for the Social Sciences</div>
<h1 class="!text-[2.15rem] !leading-[1.15] mt-2">Bayesian Additive Regression Trees for Prediction and Causal Inference</h1>
</div>

<div class="pt-5 border-t border-slate-300 flex items-center justify-between text-sm text-slate-700">
<div><strong class="text-slate-900 text-base">Drew Herren · December 7, 2026</strong></div>
</div>
</div>

<!--
Welcome everyone! Today we'll build intuition for Bayesian Additive Regression Trees (BART) and Bayesian Causal Forests (BCF)—starting from tree ensembles and Bayesian generative modeling before turning to observational causal inference, cross-fitted AIPW plug-ins, and posterior summarization in R.
-->

---

<!-- Slide 2 -->
<div class="flex flex-col justify-center h-full max-w-3xl mx-auto">
<div class="eyebrow">Disclaimer</div>

# Views & Institutional Disclaimer

<div class="card-panel p-6 mt-3 border-l-4 border-l-slate-700 text-[0.98rem] text-slate-800 leading-relaxed">

**The views and opinions expressed in this presentation are solely my own and do not represent those of Google or Alphabet**

</div>
</div>

---

<!-- Slide 3 -->
<div class="eyebrow">Introduction</div>

# About Me

<div class="grid grid-cols-3 gap-4 mt-4 text-[0.82rem] text-slate-700">
<div class="card-panel p-4 space-y-2 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-500">Doctoral Training</div>

**PhD in Statistics**

Arizona State University

Machine learning for causal inference

</div>
<div class="card-panel p-4 space-y-2 border-t-4 border-t-sky-600">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">Academic Research</div>

**Postdoc**

University of Texas at Austin

BART, BCF and `stochtree`

</div>
<div class="card-panel p-4 space-y-2 border-t-4 border-t-amber-600">
<div class="text-xs font-bold uppercase tracking-wider text-amber-700">Industry Practice</div>

**Business Data Scientist**

YouTube

Causal inference and experimentation

</div>
</div>

<div class="callout-blue mt-4 text-[0.82rem]">

**Goal for today:** Build clear intuition for Bayesian Additive Regression Trees (BART) and their practical applications

</div>

---

<!-- Slide 4 -->
<div class="eyebrow">From Tree Ensembles to Bayesian Additive Regression Trees</div>

# Two Ways to Build a Tree Ensemble: Bagging vs. Boosting

<div class="grid grid-cols-2 gap-4 mt-3 text-[0.79rem] text-slate-700">
<div class="card-panel p-4 space-y-2.5 border-t-4 border-t-slate-600">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">1. Bagging / Random Forests</div>

**Average $B$ deep, independent trees:**

$$\hat{f}(x) = \frac{1}{B} \sum_{b=1}^{B} T_b(x)$$

- Grow deep, **low-bias** trees independently on bootstrap or subsampled data so each tree targets the **entire signal** $f(x)$.

</div>
<div class="card-panel p-4 space-y-2.5 border-t-4 border-t-amber-600 bg-amber-50/25">
<div class="text-xs font-bold uppercase tracking-wider text-amber-700">2. Boosting (Additive Weak Learners)</div>

**Sum $m$ shallow trees fit to residuals:**

$$\hat{f}(x) = \sum_{b=1}^{B} T_b(x)$$

- Constrain every tree to be a **shallow / weak learner** explaining only a part of the overall outcome variability.

</div>
</div>

<div class="callout-blue mt-4 text-[0.79rem]">

**Motivating Question for BART:** What if we kept boosting's **sum-of-shallow-trees** representation, but replaced greedy recursive fitting and CV tuning grids with a **Bayesian generative model and prior**?

</div>

---

<!-- Slide 5 (NEW: What Does the Bayesian Approach Offer?) -->
<div class="eyebrow">Frequentist vs Bayesian Inference</div>

# What Does the Bayesian Approach Offer?

<BayesVsFreq />

---

<!-- Slide 6 (NEW: Anatomy of a Decision Tree) -->
<div class="eyebrow">Building Blocks of Regression Tree Models</div>

# Anatomy of a Decision Tree

<TreeAnatomy>

$$g(x; T, M) = \sum_{\ell=1}^{L} \mu_\ell\,\mathbb{I}(x \in \mathcal{A}_\ell)$$

</TreeAnatomy>

---

<!-- Slide 8 (ACIC 2024 Sum-of-Partitions Smoothness & Data Sharing Visual) -->
<div class="eyebrow">Boosted Tree Mechanics</div>

# A Sum of Small Trees Induces a Refined, Smooth Partition

<AcicPartitionSum />

---

<!-- Slide 7 (BART Generative Model: Annotated Equation Boxes + Prior Mechanics) -->
<div class="eyebrow">The BART Generative Model · Chipman, George, &amp; McCulloch (2010)</div>

# BART: Like Boosting, But With a Generative Prior

<div class="space-y-2 mt-1">
<div class="card-panel px-4 py-2 border-l-4 border-l-slate-700 grid grid-cols-12 items-center">
<div class="col-span-3 text-left">
<div class="text-[0.68rem] font-bold uppercase tracking-wider text-slate-700">1 · Data Model</div>
<div class="text-[0.69rem] text-slate-500">Gaussian Likelihood</div>
</div>
<div class="col-span-9 text-center text-[0.84rem]">

$$Y_i = \sum_{j=1}^{m} g(X_i; T_j, M_j) + \epsilon_i, \qquad \epsilon_i \stackrel{\text{iid}}{\sim} \mathcal{N}(0, \sigma^2)$$

</div>
</div>

<div class="card-panel px-4 py-2 border-l-4 border-l-sky-600 bg-sky-50/25 grid grid-cols-12 items-center">
<div class="col-span-3 text-left">
<div class="text-[0.68rem] font-bold uppercase tracking-wider text-sky-800">2 · Model Prior</div>
<div class="text-[0.69rem] text-slate-500">Trees, Leaves, &amp; Noise</div>
</div>
<div class="col-span-9 text-center text-[0.82rem]">

$$p\!\big(\{(T_j, M_j)\}_{j=1}^m, \sigma^2\big) = \left[\prod_{j=1}^m p(T_j)\prod_{\ell \in \mathcal{L}_j} p(\mu_{j\ell} \mid T_j)\right] p(\sigma^2)$$

</div>
</div>
</div>

<div class="grid grid-cols-3 gap-3.5 mt-2.5 text-[0.74rem] text-slate-700">
<div class="card-panel p-3 space-y-1 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">Tree Prior · <span class="normal-case font-serif"><i>p</i>(<i>T<sub>j</sub></i>)</span></div>

Branching process prior (Chipman et al. 1998, 2010) concentrates probability mass on shallow 1–2 split trees, limiting interaction depth per tree.

</div>
<div class="card-panel p-3 space-y-1 border-t-4 border-t-amber-600">
<div class="text-xs font-bold uppercase tracking-wider text-amber-700">Leaf Prior · <span class="normal-case font-serif"><i>p</i>(<i>&mu;<sub>j&ell;</sub></i> | <i>T<sub>j</sub></i>)</span></div>

Independent $\mu_{j\ell} \sim \mathcal{N}(0, v_f / m)$ scales leaf variance inversely with $m$ ($m = 200$), shrinking each tree's step heights toward zero.

</div>
<div class="card-panel p-3 space-y-1 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">Noise &amp; Posterior · <span class="normal-case font-serif"><i>p</i>(<i>&sigma;</i><sup>2</sup>)</span></div>

Inverse-gamma prior on $\sigma^2$ completes the generative specification; MCMC samples full ensembles for finite-sample uncertainty.

</div>
</div>

---

<!-- Slide 9 (Node Depth Prior Formula at Top + Updated Barplot) -->
<div class="eyebrow">Explicit Structural Regularization</div>

# Branching Priors $(\alpha, \beta)$ Regularize Interaction Depth

<div class="card-panel px-4 py-2 mt-1 text-center text-[0.82rem]">

$$p_{\text{split}}(\eta) = \alpha (1 + d_\eta)^{-\beta}, \quad d_\eta \in \{0, 1, 2, \dots\} \qquad \Big(\text{with leaf prior } \mu_{j\ell} \sim \mathcal{N}(0,\, v_f / m)\Big)$$

</div>

<div class="grid grid-cols-12 gap-4 mt-2.5 items-center text-[0.76rem] text-slate-700">
<div class="col-span-7 card-panel p-2 fig-sm">

![Prior terminal-leaf count distributions comparing default BART and stronger shrinkage depth priors](/figures/fig_act3_depth_priors.svg)

</div>
<div class="col-span-5 space-y-2.5">
<div class="card-panel p-3 border-l-4 border-l-slate-700 space-y-1">

**Default BART ($\alpha = 0.95, \beta = 2$)**

Root splits with probability $0.95$, dropping to $0.24$ ($d = 1$) and $0.11$ ($d = 2$)—concentrating mass on 2–4 leaves for main effects and two-way interactions.

</div>
<div class="card-panel p-3 border-l-4 border-l-sky-600 bg-sky-50/30 space-y-1">

**Stronger Shrinkage ($\alpha = 0.25, \beta = 3$)**

Places $>75\%$ prior mass on 1-leaf constants and 2-leaf stumps when we expect simpler, low-order structure.

</div>
</div>
</div>

---

<!-- Slide 10 (BART Software Ecosystem & Why stochtree — Herren et al. 2026) -->
<div class="eyebrow">Open-Source BART Software Ecosystem</div>

# Existing BART Packages & Why We Built `stochtree`

<div class="grid grid-cols-2 gap-4 mt-2 text-[0.74rem] text-slate-700">
<div class="card-panel p-3.5 space-y-1.5 border-t-4 border-t-slate-600">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">Prominent Existing BART Packages</div>

- **`BART`, `dbarts`, & `bartMachine` (in R):** Classic CGM (2010) implementations (`BART` adds survival & monotone models; `dbarts` offers basic "custom sampler" interface; `bartMachine` modernizes `BayesTree` in Java).
- **`pymc-bart` & `bartz` (in Python):** Particle-Gibbs BART for probabilistic programming (`pymc-bart`) and GPU-accelerated fixed-depth BART (`bartz`).
- **`flexBART` & `softBART` (in R):** GLM-like formula interfaces for structured categorical predictors & univariate leaf regression (`flexBART`) or smooth logistic split rules (`softBART`).

<div class="callout-amber text-[0.71rem] mt-1">

**The Gap:** Recent advances were scattered across single-language research repos without a shared C++ core or extensible sampler API.

</div>
</div>
<div class="card-panel p-3.5 space-y-2 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">Core Goals of <span class="normal-case font-mono">stochtree</span></div>

- **1. First-Class in Both R & Python:** One C++ engine serving native, interoperable R and Python APIs (plus `scikit-learn` wrappers and cross-language JSON serialization).
- **2. Low-Level "Custom Sampler" Interface:** Exposes C++ sampler objects directly in R and Python so users can embed BART steps inside **custom Gibbs/MCMC samplers** (e.g., additive linear models, robust $t$-errors, various econometric models) without learning C++.
- **3. Modern Models Built In:** **BCF**, **Warm-start** XBART / XBCF, **additive group random effects**, **heteroskedastic** variance forests, and **multivariate leaf regression**.

</div>
</div>

---

<!-- Slide 11 (Zero-Weight Implied Prior Check) -->
<div class="eyebrow">Inspecting Implied Priors in stochtree</div>

# Sampling Directly From `bart()`'s Prior Before Viewing $Y$

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center">
<div class="col-span-6 card-panel p-2 fig-col">

![Zero-weight BART implied prior 50% and 95% ribbons comparing default vs strong shrinkage](/figures/fig_act3_prior_predictive_check.svg)

</div>
<div class="col-span-6 space-y-2">

<<< @/scripts/companion_demo.R#prior-predictive r

<div class="callout-blue text-[0.74rem]">

`observation_weights = rep(0, nrow(X))` zeroes out the Gaussian log-likelihood on observed $X$—letting us audit implied prior smoothness and scale before touching $Y$.

</div>
</div>
</div>

---

<!-- Slide 12 (Worked Supervised Regression Example — Predictive Performance + UQ) -->
<div class="eyebrow">Worked Supervised Regression Example (N = 200, p = 5)</div>

# Nonlinear Prediction & Uncertainty Quantification in `stochtree::bart()`

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center">
<div class="col-span-6 card-panel p-2 fig-col">

![Worked BART nonlinear regression fit and 95% credible band](/figures/fig_act1_bart_regression_demo.svg)

</div>
<div class="col-span-6 space-y-2">

<<< @/scripts/companion_demo.R#fit-bart-demo r

<div class="callout-blue text-[0.73rem]">

**Predictive Performance + Uncertainty Out of the Box:** With zero hyperparameter tuning across $p = 5$ features, `stochtree::bart()` recovers the nonlinear signal smoothly while returning pointwise 95% credible intervals via `type = "posterior"`.

</div>
</div>
</div>

---

<!-- Slide 13 (Observational Causal Setup & Conditional Mean Decomposition — Vertically Laid Out) -->
<div class="eyebrow">From Supervised Prediction to Observational Causal Inference</div>

# Observational Causal Setup & Conditional Mean Decomposition

<div class="grid grid-cols-2 gap-4 mt-1.5 text-[0.74rem] text-slate-700">
<div class="card-panel p-3.5 space-y-2 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">1. Potential Outcomes &amp; Identification</div>

- **Three observed variables:**
  - Outcome $Y_i$, binary treatment $Z_i \in \{0, 1\}$, covariates $X_i$
  - **Goal:** Estimate the causal effect of $Z_i$ on $Y_i$ given $X_i$
- **Potential outcomes ($Z_i$ binary):**
  - $Y_i(1)$ under treatment, $Y_i(0)$ under control
  - Target CATE: $\tau(x) = \mathbb{E}[Y_i(1) - Y_i(0) \mid X_i = x]$
- **Standard identification assumptions:**
  1. **Conditional ignorability:** $(Y_i(1), Y_i(0)) \perp\!\!\!\perp Z_i \mid X_i$
  2. **Overlap:** $0 < \Pr(Z_i = 1 \mid X_i = x) < 1$
  3. **SUTVA:** $Y_i = Z_i Y_i(1) + (1 - Z_i) Y_i(0)$ (no interference)

</div>
<div class="card-panel p-3.5 space-y-2 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">2. Conditional Mean Decomposition of <span class="normal-case font-serif italic">Y<sub>i</sub></span></div>

- **Decompose $Y_i$ into conditional mean + error:**

$$Y_i = \mathbb{E}[Y_i \mid Z_i, X_i] + \epsilon_i, \qquad \mathbb{E}[\epsilon_i \mid Z_i, X_i] = 0$$

- **Expand $\mathbb{E}[Y_i \mid Z_i, X_i]$ for binary $Z_i \in \{0, 1\}$:**

$$\begin{aligned}
\mathbb{E}[Y_i \mid Z_i, X_i] &= \mathbb{E}[Y_i(0) \mid X_i] + \mathbb{E}[Y_i(1) - Y_i(0) \mid X_i]\,Z_i \\
&= \underbrace{\mu(X_i)}_{\text{Baseline}} + \underbrace{\tau(X_i)}_{\text{CATE}}\,Z_i
\end{aligned}$$

- **Required assumptions:** SUTVA, overlap, and **mean conditional unconfoundedness** $\mathbb{E}[Y_i(z) \mid Z_i, X_i] = \mathbb{E}[Y_i(z) \mid X_i]$.

</div>
</div>

---

<!-- Slide 14 (NEW: Hill 2011 Single-Surface BART for Causal Inference) -->
<div class="eyebrow">S-Learner · Hill (2011)</div>

# Fitting One BART Surface to $(X_i, Z_i)$ (Hill 2011)

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center text-[0.76rem] text-slate-700">
<div class="col-span-6 card-panel p-3">
<HillResponsePlot />
<div class="text-[0.69rem] text-slate-500 text-center mt-0.5">

Dotted curves show fitted $\hat{f}(X, 1)$ and $\hat{f}(X, 0)$; vertical gap estimates $\hat{\tau}(X)$

</div>
</div>
<div class="col-span-6 space-y-2.5">
<div class="card-panel p-3.5 space-y-1.5 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">Hill (2011) Response-Surface Recipe</div>

1. **Fit one BART model** treating $Z_i$ as an additional covariate alongside $X_i$:

$$Y_i = f(X_i, Z_i) + \epsilon_i, \qquad f \sim \text{BART}(\alpha, \beta, m)$$

2. **Contrast counterfactual predictions** on each posterior draw $s$:

$$\hat{\tau}^{(s)}(X_i) = f^{(s)}(X_i, 1) - f^{(s)}(X_i, 0)$$

</div>
<div class="callout-amber text-[0.74rem]">

Flexible nonlinear regression handles interactions automatically—*unless* regularizing $f(X_i, Z_i)$ as a single surface distorts the smaller treatment contrast $\tau(X_i)$!

</div>
</div>
</div>

---

<!-- Slide 15 (RIC Without Plot: Centered MSE Decomposition + Regularization Constraints) -->
<div class="eyebrow">Why Regularization Can Bias Causal Effects · Hahn, Murray, &amp; Carvalho (2020)</div>

# Regularization-Induced Confounding (RIC) in ML-Based Causal Inference

<div class="card-panel px-5 py-3 mt-1.5 text-center">
<div class="text-[0.68rem] font-bold uppercase tracking-wider text-slate-500 mb-1">Prediction Loss Decomposition for <span class="normal-case font-serif italic">f&#x0302;(X, Z) = &mu;&#x0302;(X) + Z &tau;&#x0302;(X)</span></div>

$$\mathbb{E}\!\left[\big(Y - \hat{f}(X, Z)\big)^2\right] = \sigma^2 + \mathbb{E}\!\left[\Big(\underbrace{\big(\mu(X) - \hat{\mu}(X)\big)}_{\text{Prognostic error (dominates)}} + Z\underbrace{\big(\tau(X) - \hat{\tau}(X)\big)}_{\text{Treatment effect error (small)}}\Big)^2\right]$$

</div>

<div class="grid grid-cols-2 gap-4 mt-3 text-[0.76rem] text-slate-700">
<div class="card-panel p-3.5 space-y-1.5 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">1. Regularization as Complexity Constraints</div>

- Every ML method—BART, LASSO, Random Forest, Boosting, or Neural Networks—imposes **constraints on how complex $\hat{f}(X, Z)$ can get** to prevent overfitting.
- When a single learner estimates the entire surface $f(X, Z)$, baseline $\mu(X)$ and treatment effect $\tau(X)$ share **one constrained complexity budget**.

</div>
<div class="card-panel p-3.5 space-y-1.5 border-t-4 border-t-amber-600 bg-amber-50/25">
<div class="text-xs font-bold uppercase tracking-wider text-amber-700">2. Dominant <span class="normal-case font-serif italic">&mu;(X)</span> Crowds Out &amp; Biases <span class="normal-case font-serif italic">&tau;&#x0302;(X)</span></div>

- In many applications, baseline variability $\text{Var}(\mu)$ is far larger than $\text{Var}(\tau)$, so predictive MSE overwhelmingly rewards fitting $\mu(X)$.
- When $Z$ is confounded ($e(X)$ tracks $\mu(X)$), a complexity-constrained $\hat{f}(X, Z)$ uses binary $Z$ as a **low-cost shortcut** to absorb unmodeled shifts in $\mu(X)$—biasing $\hat{f}(X, 1) - \hat{f}(X, 0)$!

</div>
</div>

---

<!-- Slide 16 (BCF as a Generative Prior + Two-Part Fix for RIC) -->
<div class="eyebrow">Separating Baseline Confounding From Causal Effect Estimation · Hahn, Murray, &amp; Carvalho (2020)</div>

# Bayesian Causal Forests as a Generative Prior for Conditional Average Treatment Effects

<div class="card-panel px-4 py-2.5 mt-1 text-center">

$$Y_i = \underbrace{\mu\!\big(X_i, \hat{e}(X_i)\big)}_{\text{Prognostic Forest}} + \underbrace{\tau(X_i)}_{\text{Treatment Effect Forest}} Z_i + \epsilon_i, \qquad \epsilon_i \sim \mathcal{N}(0, \sigma^2)$$

</div>

<div class="grid grid-cols-2 gap-3.5 mt-2.5 text-[0.75rem] text-slate-700">
<div class="card-panel p-3 space-y-1 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">1. Prognostic Forest · <span class="normal-case font-serif italic text-[0.84rem]">μ(X, ê)</span></div>

Models baseline control outcomes $\mathbb{E}[Y_i(0) \mid X_i]$ with an **expressive BART prior** (250 trees, $\alpha = 0.95, \beta = 2$) plus estimated propensity $\hat{e}(X_i)$.

</div>
<div class="card-panel p-3 space-y-1 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">2. Treatment Effect Forest · <span class="normal-case font-serif italic text-[0.84rem]">τ(X)</span></div>

Models conditional causal effects $\mathbb{E}[Y_i(1) - Y_i(0) \mid X_i]$ with an **independent, conservative prior** (50 trees, $\alpha = 0.25, \beta = 3$) shrinking toward homogeneous effects.

</div>
</div>

<div class="callout-blue mt-2.5 text-[0.75rem]">

**How BCF Resolves RIC Two Ways:** **(1) Separate generative priors** regularize the prognostic forest and treatment effect forest independently rather than pooling splits in $f(X, Z)$, and **(2) including $\hat{e}(X_i)$ in the prognostic forest** gives axis-aligned baseline splits a 1D coordinate tracking multi-covariate selection!

</div>

---

<!-- Slide 17 (Implied Priors Check + Fit BCF) -->
<div class="eyebrow">Implied Function Priors</div>

# Expressive Prognostic Forest, Conservative Treatment Effect Forest

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center">
<div class="col-span-6 card-panel p-2.5 fig-col">

![Implied prior draws for the Prognostic Forest vs Treatment Effect Forest](/figures/fig_act3_asymmetric_bcf_priors.svg)

</div>
<div class="col-span-6 space-y-2">

<<< @/scripts/companion_demo.R#fit-bcf r

<div class="callout-blue text-[0.74rem]">

Uses **pure `stochtree` prior defaults**: expressive 250-tree prior on the **prognostic forest** and conservative 50-tree stump-favoring prior on the **treatment effect forest**, returning a $250 \times 1{,}000$ CATE draw matrix.

</div>
</div>
</div>

---

<!-- Slide 18 (Compare & Contrast Causal Forest vs BCF — Split Out Regularization & Data Use) -->
<div class="eyebrow">Comparing CATE Estimators</div>

# Causal Forests (`grf`) versus BCF (`stochtree`)

<div class="grid grid-cols-2 gap-4 mt-2 text-[0.75rem] text-slate-700">
<div class="card-panel p-3.5 space-y-1.5 border-t-4 border-t-amber-600">
<div class="text-xs font-bold uppercase tracking-wider text-amber-700">Causal Forests (Athey, Tibshirani, &amp; Wager 2019)</div>

$$\tilde{Y}_i = \tau(X_i)\tilde{Z}_i + \varepsilon_i, \quad \tilde{Y}_i = Y_i - \hat{m}^{(-i)}(X_i),\;\; \tilde{Z}_i = Z_i - \hat{e}^{(-i)}(X_i)$$

- **Confounding removal:** Orthogonalizes $Y$ and $Z$ via cross-fitted nuisance forests before growing CATE splits.
- **Regularization:** *Implicit* through random-forest tuning parameters (`min.node.size`, subsampling fraction, `mtry`).
- **Data use:** Splits training set to enforce **honesty**—one split places tree cutpoints, the other populates leaf estimates.
- **Uncertainty:** Asymptotic Gaussian CIs via the infinitesimal jackknife.

</div>
<div class="card-panel p-3.5 space-y-1.5 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">Bayesian Causal Forests (Hahn et al. 2020)</div>

$$Y_i = \mu\!\big(X_i, \hat{e}(X_i)\big) + \tau(X_i)Z_i + \epsilon_i, \quad \epsilon_i \sim \mathcal{N}(0, \sigma^2)$$

- **Confounding removal:** Jointly updates the prognostic forest (with $\hat{e}(X_i)$) and treatment effect forest via Bayesian backfitting.
- **Regularization:** *Explicit* through separate generative priors on the prognostic and treatment effect model components.
- **Data use:** Bayesian inference proceeds conditional on the observed dataset, which is used once via the likelihood.
- **Uncertainty:** Posterior credible intervals directly from MCMC samples.

</div>
</div>

---

<!-- Slide 19 (Synthetic Motivating Example: Motivation Top -> DGP Equations Middle -> Sim Study Bottom) -->
<div class="eyebrow">Observational Simulation Design</div>

# Synthetic Motivating Example

<div class="callout-blue mt-1 text-[0.73rem]">

**Substantive Motivation:** Voter-mobilization campaign ($Z_i$) and turnout ($Y_i$) across precincts with correlated covariates $X_{i,1}, \dots, X_{i,10} \in [0, 1]$—historical turnout ($X_1$), income ($X_2$), partisan margin ($X_3$), urbanicity ($X_4$), and six noise features ($X_5 \dots X_{10}$). Organizers target high-baseline precincts ($e(X_i)$ tracks $\mu(X_i)$), while mobilization lift $\tau(X_i)$ rises along $X_1$ and tapers off in uncompetitive precincts ($X_3$).

</div>

<div class="card-panel px-4 py-2 mt-2 text-[0.71rem] text-slate-700">

$$\begin{aligned}
\mu(X_i) &= 1.6\sin(\pi X_{i,2}) + 2.0(X_{i,3} - 0.5)^2 + 1.2(X_{i,2} - 0.5)(X_{i,4} - 0.5) + 0.6 X_{i,4} + 0.3 X_{i,1} \\
\tau(X_i) &= 0.50 + 1.10 \Lambda\!\big(6(X_{i,1} - 0.5)\big) - 0.80(X_{i,3} - 0.5) \\
e(X_i) &= 0.15 + 0.70\,\Lambda\!\Big(\mu(X_i) - 0.3 X_{i,1} - 0.1\sin(\pi X_{i,2}) + 0.4(X_{i,3} - 0.5)^2 - 1.4592\Big)\\
Z_i &\sim \text{Bernoulli}\!\big(e(X_i)\big),\\
Y_i &= \mu(X_i) + \tau(X_i)Z_i + \epsilon_i,\\
\epsilon_i &\sim \mathcal{N}(0, 0.45^2),\\
\Lambda(u) &= (1 + e^{-u})^{-1}
\end{aligned}$$

</div>

<div class="callout-amber mt-2 text-[0.73rem]">

**Simulation Study:** **200 independent replications** of $N = 250$ precincts and $p = 10$ covariates ($e(X_i) \in [0.15, 0.85]$), evaluating **ATE and CATE RMSE** alongside **repeated-sample 95% interval coverage**.

</div>

---

<!-- Slide 20 (True vs Fitted Precinct CATEs — Single Callout, No "Coverage" Label) -->
<div class="eyebrow">Single-Sample Unit-Level CATE Recovery (N = 250)</div>

# True vs. Fitted Precinct CATEs With 95% Intervals

<div class="card-panel p-2.5 mt-1.5 fig-box">

![True versus estimated precinct CATEs with 95% intervals comparing grf and stochtree::bcf](/figures/fig_act2_cate_comparison.svg)

</div>

<div class="callout-blue mt-2.5 text-[0.76rem]">

**Single-Sample Comparison:** Out-of-the-box `stochtree::bcf` estimates precinct-level CATEs $\tau(X_i)$ much more closely along the 45° truth line (**RMSE `0.18` vs. `0.26`**) and produces substantially better-calibrated 95% intervals than `grf::causal_forest`.

</div>

---

<!-- Slide 21 (200-Rep Monte Carlo Table) -->
<script setup>
import summary from './data/benchmark_summary.json'
const fmt = (v, d = 3) => (v == null ? '—' : v.toFixed(d))
const pct = (v) => (v == null ? '—' : `${(100 * v).toFixed(1)}%`)
</script>

<div class="eyebrow">200-Replication Monte Carlo Comparison</div>

# Finite-Sample ATE & CATE Calibration ($N = 250$)

<div class="card-panel p-4 mt-2">
<table class="metric-table">
  <thead>
    <tr class="border-b-2 border-slate-300 text-left text-slate-700">
      <th>Estimator (200 i.i.d. Replications, <i>N</i> = 250, <i>p</i> = 10)</th>
      <th class="text-right">ATE RMSE</th>
      <th class="text-right">ATE 95% Cov.</th>
      <th class="text-right">CATE RMSE</th>
      <th class="text-right">CATE 95% Cov.</th>
    </tr>
  </thead>
  <tbody class="divide-y divide-slate-200">
    <tr>
      <td>Honest Causal Forest (<code>grf::causal_forest</code>, 2,000 trees)</td>
      <td class="text-right font-mono">{{ fmt(summary.act2_cate.grf.ate_rmse) }}</td>
      <td class="text-right font-mono text-amber-700 font-semibold">{{ pct(summary.act2_cate.grf.ate_cov95) }}</td>
      <td class="text-right font-mono">{{ fmt(summary.act2_cate.grf.cate_rmse) }}</td>
      <td class="text-right font-mono text-amber-700 font-semibold">{{ pct(summary.act2_cate.grf.cate_cov95) }}</td>
    </tr>
    <tr class="bg-sky-50/80 font-semibold text-slate-900">
      <td>Bayesian Causal Forest (<code>stochtree::bcf</code>, default priors)</td>
      <td class="text-right font-mono text-sky-800">{{ fmt(summary.act2_cate.bcf.ate_rmse) }}</td>
      <td class="text-right font-mono text-sky-800">{{ pct(summary.act2_cate.bcf.ate_cov95) }}</td>
      <td class="text-right font-mono text-sky-800">{{ fmt(summary.act2_cate.bcf.cate_rmse) }}</td>
      <td class="text-right font-mono text-sky-800">{{ pct(summary.act2_cate.bcf.cate_cov95) }}</td>
    </tr>
  </tbody>
</table>
</div>

<div class="grid grid-cols-2 gap-3 mt-3.5 text-[0.78rem]">
<div class="callout-amber">

**Where Asymptotics Break Down ($N = 250$):** Residualization noise and honest sample splitting push `grf` below nominal 95% coverage on **both ATE ({{ pct(summary.act2_cate.grf.ate_cov95) }}) and unit CATEs ({{ pct(summary.act2_cate.grf.cate_cov95) }})**.

</div>
<div class="callout-blue">

**Generative Payoff:** Out-of-the-box `stochtree::bcf` cuts ATE RMSE by ~40% while achieving **{{ pct(summary.act2_cate.bcf.ate_cov95) }} ATE coverage** and **{{ pct(summary.act2_cate.bcf.cate_cov95) }} CATE coverage**.

</div>
</div>

---

<!-- Slide 22 (NEW: Sequential Sum-of-Trees Sampling Target Visual) -->
<div class="eyebrow">Posterior Sampling Across an Additive Tree Ensemble</div>

# Sampling One Tree at a Time From a Sum of $m$ Trees

<SequentialSumTarget />

---
clicks: 3
---

<!-- Slide 23 (Interactive Bayesian Backfitting With KaTeX MH Ratio) -->
<div class="eyebrow">Posterior Sampling</div>

# Bayesian Backfitting Intuition (Chipman, George, & McCulloch 2010)

<BackfitAnimation :step="$slidev.nav.clicks">
<template #eq0>

$$Y_i = g\!\big(X_i;\, T_j^{(t)}, M_j^{(t)}\big) + \sum_{k \neq j} g(X_i;\, T_k, M_k) + \epsilon_i$$

</template>
<template #eq1>

$$r_{-j,i} \equiv Y_i - \sum_{k \neq j} g(X_i;\, T_k, M_k) \;\sim\; \mathcal{N}\!\big(g(X_i;\, T_j, M_j),\, \sigma^2\big)$$

</template>
<template #eq2>

$$\alpha(T_j \to T_j^*) = \min\!\left\{1,\; \frac{q(T_j^* \to T_j)\,p(r_{-j}, T_j^* \mid \sigma^2)}{q(T_j \to T_j^*)\,p(r_{-j}, T_j \mid \sigma^2)}\right\}$$

</template>
<template #eq3>

$$\mu_{j\ell}^{(t+1)} \mid T_j^{(t+1)}, r_{-j}, \sigma^2 \;\sim\; \mathcal{N}(m_\ell, V_\ell), \quad \ell = 1, \dots, L_j$$

</template>
</BackfitAnimation>

<!--
Step through clicks 0 -> 1 -> 2 -> 3: watch how both the tree topology on the left and the KaTeX conditioning equation on the right update together from initial tree -> partial residual -> Grow/Prune MH proposal (full Grow & Prune ratios in Appendix A1) -> conjugate Gibbs leaf draw.
-->

---

<!-- Slide 24 (Explain GFR, XBART, & XBCF) -->
<div class="eyebrow">Accelerated Tree Sampling · He &amp; Hahn (2023); Krantsevich, He, &amp; Hahn (2023)</div>

# Why the "Grow-From-Root" Algorithm (XBART & XBCF) Exists

<div class="grid grid-cols-2 gap-4 mt-2 text-[0.77rem] text-slate-700">
<div class="card-panel p-4 space-y-2 border-t-4 border-t-slate-600">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">The Cold-Start MCMC Bottleneck</div>

**Local single-node birth–death random walk**

- Standard BART & BCF initialize all trees as 1-leaf stumps and propose **one local split/prune step per tree** each sweep.
- Discovering multi-way nonlinearities or escaping poor early splits can require **1,000+ burn-in iterations**—slowing down simulations and cross-fitting.

</div>
<div class="card-panel p-4 space-y-2 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">Grow-From-Root (GFR) in XBART &amp; XBCF</div>

**Top-down stochastic recursion on partial residuals**

- **XBART** (for BART) and **XBCF** (for BCF) rebuild each tree **recursively from the root** on $r_{-j}$.
- At each node, evaluate candidate cutpoints $(v, c)$ plus a "stop splitting" option $\varnothing$ via marginal data fit and prior penalties, then **sample splits multinomially**.

</div>
</div>

<div class="callout-blue mt-3 text-[0.78rem]">

**Warm-Start BCF (`stochtree` workflow):** Use `num_gfr = 10` fast GFR sweeps to jump directly into high-posterior tree structures, then hand those trees to standard MCMC (`num_mcmc = 500–1,000`) for calibrated Bayesian uncertainty!

</div>

---

<!-- Slide 25 (Warm-Start Benchmark) -->
<script setup>
import summary from './data/benchmark_summary.json'
const fmt = (v, d = 3) => (v == null ? '—' : v.toFixed(d))
const pct = (v) => (v == null ? '—' : `${(100 * v).toFixed(1)}%`)
const speedup = (
  summary.act3_warmstart.bcf_cold.runtime_sec /
  summary.act3_warmstart.bcf_warmstart.runtime_sec
).toFixed(1)
</script>

<div class="eyebrow">GFR Initialization + MCMC Exploration</div>

# Warm-Start BCF Runs {{ speedup }}× Faster While Preserving Coverage

<div class="text-[0.79rem] text-slate-700 mt-1">

Pure **XBART / XBCF** (`num_gfr = 10, num_mcmc = 0`) is ultra-fast for point prediction, but **omitting MCMC afterward severely under-covers** causal estimands:

</div>

<div class="card-panel p-3.5 mt-2.5">
<table class="metric-table">
  <thead>
    <tr class="border-b-2 border-slate-300 text-left text-slate-700">
      <th><code>stochtree::bcf()</code> Sampler Configuration (50 i.i.d. Reps, <i>N</i> = 250)</th>
      <th class="text-right">Runtime</th>
      <th class="text-right">ATE 95% Cov.</th>
      <th class="text-right">CATE RMSE</th>
      <th class="text-right">CATE 95% Cov.</th>
    </tr>
  </thead>
  <tbody class="divide-y divide-slate-200">
    <tr>
      <td>Cold-Start MCMC (<code>0</code> GFR + <code>1,000</code> burn-in + <code>1,000</code> MCMC)</td>
      <td class="text-right font-mono">{{ summary.act3_warmstart.bcf_cold.runtime_sec.toFixed(2) }}s</td>
      <td class="text-right font-mono">{{ pct(summary.act3_warmstart.bcf_cold.ate_cov95) }}</td>
      <td class="text-right font-mono">{{ fmt(summary.act3_warmstart.bcf_cold.cate_rmse) }}</td>
      <td class="text-right font-mono">{{ pct(summary.act3_warmstart.bcf_cold.cate_cov95) }}</td>
    </tr>
    <tr>
      <td>Pure XBCF Only (<code>10</code> GFR + <code>0</code> burn-in + <code>0</code> MCMC; heuristic sweeps)</td>
      <td class="text-right font-mono">{{ summary.act3_warmstart.bcf_xbart_only.runtime_sec.toFixed(2) }}s</td>
      <td class="text-right font-mono text-amber-700 font-semibold">{{ pct(summary.act3_warmstart.bcf_xbart_only.ate_cov95) }}</td>
      <td class="text-right font-mono">{{ fmt(summary.act3_warmstart.bcf_xbart_only.cate_rmse) }}</td>
      <td class="text-right font-mono text-amber-700 font-semibold">{{ pct(summary.act3_warmstart.bcf_xbart_only.cate_cov95) }}</td>
    </tr>
    <tr class="bg-sky-50/80 font-semibold text-slate-900">
      <td>Warm-Start BCF (<code>10</code> GFR + <code>100</code> burn-in + <code>500</code> MCMC)</td>
      <td class="text-right font-mono text-sky-800">{{ summary.act3_warmstart.bcf_warmstart.runtime_sec.toFixed(2) }}s</td>
      <td class="text-right font-mono text-sky-800">{{ pct(summary.act3_warmstart.bcf_warmstart.ate_cov95) }}</td>
      <td class="text-right font-mono text-sky-800">{{ fmt(summary.act3_warmstart.bcf_warmstart.cate_rmse) }}</td>
      <td class="text-right font-mono text-sky-800">{{ pct(summary.act3_warmstart.bcf_warmstart.cate_cov95) }}</td>
    </tr>
  </tbody>
</table>
</div>

<div class="callout-amber mt-3 text-[0.78rem]">

**Best of Both Worlds:** Pure GFR (`0 MCMC`) collapses to **{{ pct(summary.act3_warmstart.bcf_xbart_only.ate_cov95) }} ATE / {{ pct(summary.act3_warmstart.bcf_xbart_only.cate_cov95) }} CATE coverage**; handing GFR trees to 500 MCMC draws restores **{{ pct(summary.act3_warmstart.bcf_warmstart.ate_cov95) }} ATE coverage** in {{ summary.act3_warmstart.bcf_warmstart.runtime_sec.toFixed(2) }}s!

</div>

---

<!-- Slide 26 (AIPW Bridge Slide — Updated Labels & Copy) -->
<div class="flex flex-col justify-center h-full max-w-4xl mx-auto space-y-4">
<div>
<div class="eyebrow">Bridging Generative Priors &amp; Doubly-Robust Scores</div>

# "This All Seems Interesting, But I Still Want to Use AIPW"

<div class="font-serif text-[1.28rem] text-sky-800 font-semibold mt-1">

You can still use BART as a base learner!

</div>
</div>

<div class="grid grid-cols-3 gap-4 pt-1 text-[0.78rem] text-slate-700">
<div class="card-panel p-4 space-y-1.5">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">Keep Frequentist Operating Characteristics</div>

Retain 5-fold cross-fitting, doubly-robust AIPW scores $\hat{\psi}_i$, and standard frequentist `sd(psi) / sqrt(N)` confidence intervals.

</div>
<div class="card-panel p-4 space-y-1.5 border-sky-200 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">Upgrade the Nuisance Fits</div>

Swap LASSO or Random Forest for out-of-the-box `stochtree::bart()` on $\hat{\mu}_0(X)$, $\hat{\mu}_1(X)$, and $\hat{e}(X)$.

</div>
<div class="card-panel p-4 space-y-1.5">
<div class="text-xs font-bold uppercase tracking-wider text-amber-700">No Need for Costly Tuning</div>

BART's favorable small-sample performance avoids the need for expensive cross-validation to tune base learner hyperparameters.

</div>
</div>
</div>

---

<!-- Slide 27 (200-Rep 5-Fold AIPW Benchmark) -->
<script setup>
import summary from './data/benchmark_summary.json'
const fmt = (v, d = 3) => (v == null ? '—' : v.toFixed(d))
const pct = (v) => (v == null ? '—' : `${(100 * v).toFixed(1)}%`)
</script>

<div class="eyebrow">200-Replication 5-Fold Cross-Fitted AIPW Benchmark</div>

# Plugging Default `stochtree::bart` Into AIPW Restores Coverage

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center">
<div class="col-span-6 card-panel p-2 fig-sm">

![5-fold cross-fitted AIPW sampling error across Lasso, Honest RF, and BART](/figures/fig_act4_dml_nuisance.svg)

</div>
<div class="col-span-6 space-y-2.5">
<div class="card-panel p-3">
<table class="metric-table">
  <thead>
    <tr class="border-b-2 border-slate-300 text-left text-slate-700">
      <th>5-Fold Base Learner</th>
      <th class="text-right">μ<sub>Z</sub> RMSE</th>
      <th class="text-right"><i>e</i> RMSE</th>
      <th class="text-right">ATE RMSE</th>
      <th class="text-right">95% Cov.</th>
    </tr>
  </thead>
  <tbody class="divide-y divide-slate-200">
    <tr>
      <td>Lasso (<code>cv.glmnet</code>)</td>
      <td class="text-right font-mono">{{ fmt(summary.act4_aipw.aipw_lasso.outcome_rmse) }}</td>
      <td class="text-right font-mono">{{ fmt(summary.act4_aipw.aipw_lasso.propensity_rmse) }}</td>
      <td class="text-right font-mono">{{ fmt(summary.act4_aipw.aipw_lasso.ate_rmse) }}</td>
      <td class="text-right font-mono text-amber-700 font-semibold">{{ pct(summary.act4_aipw.aipw_lasso.ate_cov95) }}</td>
    </tr>
    <tr>
      <td>Honest RF (<code>grf</code>)</td>
      <td class="text-right font-mono">{{ fmt(summary.act4_aipw.aipw_rf.outcome_rmse) }}</td>
      <td class="text-right font-mono">{{ fmt(summary.act4_aipw.aipw_rf.propensity_rmse) }}</td>
      <td class="text-right font-mono">{{ fmt(summary.act4_aipw.aipw_rf.ate_rmse) }}</td>
      <td class="text-right font-mono text-amber-700 font-semibold">{{ pct(summary.act4_aipw.aipw_rf.ate_cov95) }}</td>
    </tr>
    <tr class="bg-sky-50/80 font-semibold text-slate-900">
      <td>BART (<code>stochtree</code>)</td>
      <td class="text-right font-mono text-sky-800">{{ fmt(summary.act4_aipw.aipw_bart.outcome_rmse) }}</td>
      <td class="text-right font-mono text-sky-800">{{ fmt(summary.act4_aipw.aipw_bart.propensity_rmse) }}</td>
      <td class="text-right font-mono text-sky-800">{{ fmt(summary.act4_aipw.aipw_bart.ate_rmse) }}</td>
      <td class="text-right font-mono text-sky-800">{{ pct(summary.act4_aipw.aipw_bart.ate_cov95) }}</td>
    </tr>
  </tbody>
</table>
</div>
<div class="callout-blue text-[0.75rem]">

**Same Frequentist AIPW Formula, Better Nuisance Fits:** At $N = 250$, Honest RF drops to **{{ pct(summary.act4_aipw.aipw_rf.ate_cov95) }}** coverage, whereas default `stochtree::bart` improves both $\hat{\mu}_z$ and $\hat{e}$—cutting ATE RMSE in half (**{{ fmt(summary.act4_aipw.aipw_bart.ate_rmse) }}**) and achieving **{{ pct(summary.act4_aipw.aipw_bart.ate_cov95) }}** coverage!

</div>
</div>
</div>

---

<!-- Slide 28 (Multi-Click Code Highlighting Across the 3 AIPW + BART Steps) -->
<div class="eyebrow">Plug-In R Workflow</div>

# 5-Fold Cross-Fitted AIPW with `stochtree::bart()`

<div class="grid grid-cols-12 gap-4 mt-1 items-center">
<div class="col-span-5 space-y-2 text-[0.74rem] text-slate-700">
<div
  class="card-panel p-3 border-l-4 border-l-sky-600 transition-all duration-200"
  :class="$slidev.nav.clicks === 1 ? 'ring-2 ring-sky-500 bg-sky-50/40 shadow-sm' : ($slidev.nav.clicks > 0 ? 'opacity-35' : '')"
>

**1. Out-of-Fold Propensity**

Fit binary `bart()` on $Z_{\text{tr}}$; predict `scale = "probability"` on held-out fold $k$.

</div>
<div
  class="card-panel p-3 border-l-4 border-l-slate-700 transition-all duration-200"
  :class="$slidev.nav.clicks === 2 ? 'ring-2 ring-sky-600 bg-sky-50/40 shadow-sm' : ($slidev.nav.clicks > 0 ? 'opacity-35' : '')"
>

**2. PS-Augmented Joint Outcome BART**

Fit default `bart()` on $(X_{\text{tr}}, \hat{e}_{\text{tr}}, Z_{\text{tr}})$ to pool baseline signal across arms, then predict at $Z = 0, 1$.

</div>
<div
  class="card-panel p-3 border-l-4 border-l-amber-600 transition-all duration-200"
  :class="$slidev.nav.clicks === 3 ? 'ring-2 ring-amber-500 bg-amber-50/40 shadow-sm' : ($slidev.nav.clicks > 0 ? 'opacity-35' : '')"
>

**3. Frequentist Score & Inference**

Evaluate $\hat{\psi}_i$ across all $N$ held-out predictions: `mean(psi)` and `sd(psi) / sqrt(N)`.

</div>
</div>
<div class="col-span-7 aipw-code-steps">

<<< @/scripts/companion_demo.R#aipw-bart r {all|3-8|9-15|17-20}

</div>
</div>

<!--
Advance through clicks 1 -> 2 -> 3 to highlight each step with a dashed outline in the R snippet while graying out the remaining code and cards.
-->

---

<!-- Slide 29 (Interpretability & Bayesian Surrogate Summarization — DSS & Woody et al. 2020) -->
<div class="eyebrow">Interpreting Flexible Causal Ensembles</div>

# From Posterior Ensembles to Interpretable Summaries

<div class="grid grid-cols-2 gap-4 mt-2 text-[0.77rem] text-slate-700">
<div class="card-panel p-4 space-y-2 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">The Interpretability Gap in Tree Ensembles</div>

Fitting BCF yields an $N \times S$ matrix of unit-level CATE draws $\tau^{(s)}(X_i)$ summed across 50+ trees—great for prediction, hard to explain directly. 
Oftentimes, we are ultimately interested in questions like:

- *"Which discrete subgroups respond most strongly to the intervention?"*
- *"How much does $X_1$ or $X_3$ drive the treatment effect we learned?"*
- *"How much of the total heterogeneity can a simple model explain?"*

Standard ML interpretability methods (LIME, SHAP, etc) fit an **interpretable surrogate model** to model predictions $\hat{\tau}(X_i)$ to address these questions.

</div>
<div class="card-panel p-4 space-y-2 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">Posterior Summarization</div>

- **Bayesian approach to interpretability (Hahn & Carvalho 2015; Woody et al. 2020):** Fit a surrogate model $\Gamma$ to summarize $\tau(X_i)$, and **project every posterior draw $\tau^{(s)}(X_i)$** through it.
- Delivers interpretable subgroups and partial effects **with posterior uncertainty** — without refitting the original model (and thus "data snooping" / using the data multiple times).

</div>
</div>

---

<!-- Slide 30 (Equations LHS + Explanatory Bullets on Gamma & R2 RHS) -->
<div class="eyebrow">Decision-Theoretic Projection · Woody, Carvalho, &amp; Murray (2020)</div>

# Projecting Posterior Draws & Auditing Summary $R_\gamma^2$

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center text-[0.75rem] text-slate-700">
<div class="col-span-7 card-panel p-3.5 space-y-2">

**1. Optimal Point Summary Minimizes Posterior Predictive Loss**

$$\hat{\gamma} = \arg\min_{\gamma \in \Gamma} \mathbb{E}\!\left[\|\tau - \gamma\|_2^2 \,\big|\, Y\right] = \arg\min_{\gamma \in \Gamma} \sum_{i=1}^N \big(\bar{\tau}(X_i) - \gamma(X_i)\big)^2$$

**2. Draw-by-Draw Uncertainty Propagation ($s = 1 \dots S$)**

Lock the interpretable structure ($\mathcal{T}$ or spline basis $B$) on $\bar{\tau}(X)$, then project **every posterior draw** $\gamma^{(s)} = \mathcal{P}_\Gamma(\tau^{(s)})$ and compute summary $R_\gamma^2$:

$$R_\gamma^{2\,(s)} = 1 - \frac{\sum_{i=1}^N \big(\tau^{(s)}(X_i) - \gamma^{(s)}(X_i)\big)^2}{\sum_{i=1}^N \big(\tau^{(s)}(X_i) - \bar{\tau}^{(s)}\big)^2}$$

</div>
<div class="col-span-5 space-y-2.5">
<div class="card-panel p-3.5 space-y-1 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">What Is <span class="normal-case font-serif text-[0.83rem]"><i>&gamma;</i> &isin; &Gamma;</span>?</div>

- $\Gamma$ is any **interpretable surrogate family** over $X$—such as a shallow **CART tree** (discrete subgroups) or an **additive GAM** (smooth partial curves).
- $\gamma^{(s)}(X_i)$ is the best approximation inside $\Gamma$ to draw $s$'s full 50-tree CATE surface.

</div>
<div class="card-panel p-3.5 space-y-1 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">Why Compute Summary <span class="normal-case font-serif text-[0.83rem]"><i>R<sub>&gamma;</sub></i><sup>2</sup></span>?</div>

- Quantifies **what fraction of total posterior CATE variation** the simple summary $\gamma$ actually captures.
- Flags when a coarse surrogate oversimplifies smooth or higher-order heterogeneity.

</div>
</div>
</div>

---

<!-- Slide 31 (Complexity–Interpretability R2 Frontier) -->
<div class="eyebrow">Auditing Summary Granularity</div>

# Complexity–Interpretability $R_\gamma^2$ Frontier Across Summaries

<div class="card-panel p-2.5 mt-1.5 fig-box">

![Posterior summary R2 distributions across CART depths 1-3 vs Additive GAM](/figures/fig_act5_summary_r2_tradeoff.svg)

</div>

<div class="callout-blue mt-2.5 text-[0.78rem]">

**Comparing Discrete & Smooth Summaries on the Same Posterior:** Depth-2 CART (4 subgroups) captures **67%** of posterior CATE variation (`0.67`) with three simple threshold rules, while a 4-covariate **Additive GAM** (`s(X1)..s(X4)`) reaches **82%** (`0.82`).

</div>

---

<!-- Slide 32 (Plotted Summary Tree on LHS + Subgroup Posteriors on RHS) -->
<div class="eyebrow">Discrete Subgroup Discovery via Depth-2 CART Projection</div>

# Fitted Summary Decision Tree & Subgroup Posteriors

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center">
<div class="col-span-6 card-panel p-2 fig-col">

![Fitted Depth-2 CART summary decision tree splitting on Turnout X1 and Margin X3](/figures/fig_act5_summary_tree_diagram.svg)

</div>
<div class="col-span-6 card-panel p-2 fig-col">

![Projected subgroup CATE posterior densities and 95% credible intervals](/figures/fig_act5_subgroup_tree_posteriors.svg)

</div>
</div>

<div class="callout-blue mt-2.5 text-[0.75rem]">

**Recovering True Moderators:** CART splits exclusively on **Turnout $X_1$** and **Partisan Margin $X_3$**—isolating high-turnout precincts (`+1.39 [1.15, 1.58]`) from low-turnout uncompetitive precincts (`+0.74 [0.52, 0.96]`, $\Pr(\tau_{\text{top}} > \tau_{\text{bottom}} \mid Y) = 1.000$).

</div>

---

<!-- Slide 33 (Additive GAM Summary + Centered Offset Note) -->
<div class="eyebrow">Continuous Moderation Summary via Penalized GAM Projection</div>

# Smooth Partial CATE Offsets Across $X_1 \dots X_4$ in 12 Lines of R

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center">
<div class="col-span-6 card-panel p-2 fig-col">

![Centered additive GAM partial moderation curves across X1, X2, X3, and X4](/figures/fig_act5_additive_gam_summary.svg)

</div>
<div class="col-span-6 space-y-2">

<<< @/scripts/companion_demo.R#posterior-summary-gam r

<div class="callout-amber text-[0.73rem]">

**Centered Partial Offsets ($R_\gamma^2 = 0.82$):** Curves plot deviations around mean CATE $\bar{\tau}$ (`0` = sample-average effect)—nailing the $X_1$ S-curve and negative $X_3$ slope while shrinking non-moderators $X_2, X_4$ flat to zero!

</div>
</div>
</div>

---

<!-- Slide 34 (Practical Workflow Summary: Prior Checks -> BCF Fitting -> Posterior Summarization + Alternatives/Extensions) -->
<div class="eyebrow">Putting It All Together in Applied Research</div>

# End-to-End `stochtree` Workflow & Practical Summary

<div class="grid grid-cols-3 gap-4 mt-2.5 text-[0.76rem] text-slate-700">
<div class="card-panel p-4 space-y-2 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">1 · Prior Checks</div>

**Inspect Implied Priors First**

Simulate `bart()` or `bcf()` with `observation_weights = rep(0, n)` and `num_gfr = 0` on observed $X$ to verify prior smoothness and scale before viewing $Y$.

</div>
<div class="card-panel p-4 space-y-2 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">2 · BCF Model Fitting</div>

**Warm-Start `stochtree::bcf()`**

Fit separate prognostic and treatment effect forests (with $\hat{e}(X_i)$ and `num_gfr` warm-start + MCMC draws) for calibrated finite-sample ATE and CATE posteriors.

</div>
<div class="card-panel p-4 space-y-2 border-t-4 border-t-amber-600">
<div class="text-xs font-bold uppercase tracking-wider text-amber-700">3 · Posterior Summarization</div>

**Project CATE Draws onto $\Gamma$**

Project posterior draws $\tau^{(s)}(X_i)$ onto interpretable CART subgroup trees or additive GAMs, reporting summary $R_\gamma^2$ and subgroup contrasts.

</div>
</div>

<div class="card-panel p-3.5 mt-3 border-l-4 border-l-sky-600 bg-sky-50/40 space-y-1.5 text-[0.75rem] text-slate-700">

- **Alternatives:** Use `stochtree::bart()` elsewhere in your causal workflow—for example, as a plug-in base learner inside **AIPW, TMLE, or DML**.
- **Extensions in `stochtree`:** **Observation weights**, **additive group random effects**, **forest-based heteroskedasticity**, and **ordinal outcome modeling**.

</div>

---

<!-- Slide 35 (NEW Split Page 1: Try It! + QR Code + Installation + Appendix Jump Links) -->
<div class="eyebrow">Open-Source Software &amp; Replication</div>

# Try It! Getting Started With `stochtree`

<div class="grid grid-cols-12 gap-4 mt-2 items-center text-[0.75rem] text-slate-700">
<div class="col-span-5 space-y-2.5">
<div class="card-panel p-4 flex items-center gap-3.5">
<img src="/figures/qr_stochtree.svg" alt="QR code for https://stochtree.ai" class="w-26 h-26 shrink-0 rounded border border-slate-200 p-1 bg-white" />
<div class="space-y-1 text-[0.72rem] min-w-0">

**Documentation & Links**

- **Docs:** [stochtree.ai](https://stochtree.ai)
- **GitHub:** [`StochasticTree/stochtree`](https://github.com/StochasticTree/stochtree)
- **Replication Repo:** [`andrewherren/bartlecture2026`](https://github.com/andrewherren/bartlecture2026)

</div>
</div>

<div class="flex flex-col items-start gap-1.5 pt-0.5">
<Link to="mh-appendix" class="appendix-jump-link">Appendix: Grow &amp; Prune MH Ratios →</Link>
<Link to="multilevel-appendix" class="appendix-jump-link">Appendix: Hierarchical Random Effects →</Link>
<Link to="weights-appendix" class="appendix-jump-link">Appendix: Observation &amp; Survey Weights →</Link>
<Link to="heteroskedastic-appendix" class="appendix-jump-link">Appendix: Heteroskedastic Variance Forests →</Link>
<Link to="leaf-regression-appendix" class="appendix-jump-link">Appendix: Multivariate Leaf Regression →</Link>
</div>
</div>

<div class="col-span-7 space-y-2.5">
<div class="callout-amber text-[0.74rem]">

**Release Note:** A major **CRAN & PyPI release (0.4.6)** is coming soon! Install from **GitHub** for the latest features and updates, or grab the current release from CRAN / PyPI:

</div>

<div class="card-panel p-3.5 space-y-2">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">Install in R &amp; Python</div>

```r
# R — Latest development version (GitHub r-dev) or CRAN
remotes::install_github("StochasticTree/stochtree", ref = "r-dev")
install.packages("stochtree")
```

```bash
# Python — Latest development version (GitHub) or PyPI
pip install git+https://github.com/StochasticTree/stochtree.git
pip install stochtree
```

</div>
</div>
</div>

---

<!-- Slide 36 (Questions & Discussion) -->
<div class="flex flex-col justify-center h-full max-w-4xl mx-auto space-y-6">
<div>
<h1 class="!text-[2.4rem] !leading-[1.15] mt-2">Questions?</h1>
</div>

<div class="pt-5 border-t border-slate-300 flex items-center justify-between text-sm text-slate-600">
</div>
</div>

---

<!-- Slide 37 (References 1/2) -->
<div class="eyebrow">Bibliography (A–H)</div>

# References (1 / 2)

<div class="card-panel px-4 py-3 mt-1 space-y-1 text-[0.65rem] text-slate-700 leading-snug">

- **Alcantara, R., Hahn, P. R., Carvalho, C., & Lopes, H. (2025).** Learning conditional average treatment effects in regression discontinuity designs using Bayesian additive regression trees. *arXiv:2503.00326*.
- **Athey, S., Tibshirani, J., & Wager, S. (2019).** Generalized random forests. *Annals of Statistics*, 47(2), 1148–1178.
- **Chipman, H. A., George, E. I., & McCulloch, R. E. (1998).** Bayesian CART model search. *Journal of the American Statistical Association*, 93(443), 935–948.
- **Chipman, H. A., George, E. I., & McCulloch, R. E. (2002).** Bayesian treed models. *Machine Learning*, 48, 299–320.
- **Chipman, H. A., George, E. I., & McCulloch, R. E. (2010).** BART: Bayesian additive regression trees. *Annals of Applied Statistics*, 4(1), 266–298.
- **Deshpande, S. K., Bai, R., Balocchi, C., Starling, J. E., & Weiss, J. (2020).** VCBART: Bayesian trees for varying coefficients. *arXiv:2003.06416* (*Bayesian Analysis*, 2024).
- **Deshpande, S. K. (2024).** `flexBART`: Flexible Bayesian regression trees with categorical predictors. *Journal of Computational and Graphical Statistics*, 1–10.
- **Dorie, V. (2024).** `dbarts`: Discrete Bayesian additive regression trees sampler. *R package version 0.9-28, CRAN*.
- **Gelman, A., van Dyk, D. A., Huang, Z., & Boscardin, J. W. (2008).** Using redundant parameterizations to fit hierarchical models. *Journal of Computational and Graphical Statistics*, 17(1), 95–122.
- **Hahn, P. R., & Carvalho, C. M. (2015).** Decoupling shrinkage and selection in Bayesian linear models: A posterior summary perspective. *Journal of the American Statistical Association*, 110(509), 435–448.
- **Hahn, P. R., Murray, J. S., & Carvalho, C. M. (2020).** Bayesian regression tree models for causal inference: Regularization, confounding, and heterogeneous effects. *Bayesian Analysis*, 15(3), 965–1056.
- **He, J., & Hahn, P. R. (2023).** Stochastic tree ensembles for regularized nonlinear regression. *Journal of the American Statistical Association*, 118(541), 551–570.

</div>

---

<!-- Slide 38 (References 2/2) -->
<div class="eyebrow">Bibliography (H–Y)</div>

# References (2 / 2)

<div class="card-panel px-4 py-3 mt-1 space-y-1 text-[0.65rem] text-slate-700 leading-snug">

- **Herren, A., Hahn, P. R., Murray, J., & Carvalho, C. (2026).** StochTree: BART-based modeling in R and Python. *arXiv:2512.12051*.
- **Hill, J. L. (2011).** Bayesian nonparametric modeling for causal inference. *Journal of Computational and Graphical Statistics*, 20(1), 217–240.
- **Kapelner, A., & Bleich, J. (2016).** `bartMachine`: Machine learning with Bayesian additive regression trees. *Journal of Statistical Software*, 70(4), 1–40.
- **Krantsevich, N., He, J., & Hahn, P. R. (2023).** Stochastic tree ensembles for estimating heterogeneous effects. *Proceedings of AISTATS*, PMLR, 6120–6131.
- **Linero, A. R. (2018 / 2022).** Bayesian regression trees for high-dimensional prediction and variable selection (`SoftBart`). *JASA*, 113(522), 626–636 & *arXiv:2210.16375*.
- **Murray, J. S. (2021).** Log-linear Bayesian additive regression trees for multinomial logistic and count regression models. *Journal of the American Statistical Association*, 116(534), 756–769.
- **Petrillo, G. (2024).** Very fast Bayesian additive regression trees on GPU (`bartz`). *arXiv:2410.23244*.
- **Quiroga, M., Garay, P. G., Alonso, J. M., Loyola, J. M., & Martin, O. A. (2022).** Bayesian additive regression trees for probabilistic programming (`pymc-bart`). *arXiv:2206.03619*.
- **Sparapani, R., Spanbauer, C., & McCulloch, R. (2021).** Nonparametric machine learning and efficient computation with Bayesian additive regression trees: The `BART` R package. *Journal of Statistical Software*, 97(1), 1–66.
- **Starling, J. E., Murray, J. S., Carvalho, C. M., Bukowski, R. K., & Scott, J. G. (2020).** BART with targeted smoothing: An analysis of patient-specific stillbirth risk. *Annals of Applied Statistics*, 14(1), 28–50.
- **Woody, S., Carvalho, C. M., Hahn, P. R., & Murray, J. S. (2020).** Estimating heterogeneous effects of continuous exposures using Bayesian tree ensembles: Revisiting the impact of abortion rates on crime. *arXiv:2007.09845*.
- **Woody, S., Carvalho, C. M., & Murray, J. S. (2020).** Model interpretation through lower-dimensional posterior summarization. *arXiv:1905.07103*.
- **Yeager, D. S., Bryan, C. J., Gross, J. J., Murray, J. S., et al. (2022).** A synergistic mindsets intervention protects adolescents from stress. *Nature*, 607(7919), 512–520.

</div>

---
routeAlias: appendix
---

<!-- Slide 38 (Appendix Divider) -->
<div class="flex flex-col justify-center h-full max-w-4xl mx-auto space-y-5">
<div>
<div class="eyebrow">Supplementary Material</div>
<h1 class="!text-[2.3rem] !leading-[1.15] mt-2">Appendix</h1>
<p class="text-slate-600 text-[0.9rem] mt-2">Sampler derivations and model extensions in <code>stochtree</code></p>
</div>

<div class="pt-4 border-t border-slate-300 flex flex-wrap gap-2">
<Link to="mh-appendix" class="appendix-jump-link">A1 · Grow &amp; Prune MH Ratios →</Link>
<Link to="gfr-appendix" class="appendix-jump-link">A2 · Grow-From-Root (GFR) Theory →</Link>
<Link to="multilevel-appendix" class="appendix-jump-link">A3–A4 · Hierarchical Random Effects →</Link>
<Link to="weights-appendix" class="appendix-jump-link">A5 · Observation &amp; Survey Weights →</Link>
<Link to="heteroskedastic-appendix" class="appendix-jump-link">A6 · Heteroskedastic Variance Forests →</Link>
<Link to="leaf-regression-appendix" class="appendix-jump-link">A7 · Multivariate Leaf Regression →</Link>
</div>
</div>

---
routeAlias: mh-appendix
---

<!-- Slide 37 (Appendix A1: Explicit Grow & Prune Metropolis–Hastings Ratios) -->
<div class="eyebrow">Appendix A1 · Bayesian Backfitting Metropolis–Hastings Details</div>

# Explicit Grow & Prune Metropolis–Hastings Acceptance Ratios

<div class="card-panel px-4 py-2.5 mt-1 space-y-1.5 text-[0.72rem] text-slate-700">

**1. Grow (Birth) Move $T \to T^*$** (split terminal leaf $\eta$ at depth $d_\eta$ into child leaves $\eta_L, \eta_R$; split-rule prior $p_{\text{rule}}(\eta)$ cancels):

$$\alpha_{\text{grow}}(T \to T^*) = \min\!\left\{1,\; \frac{p_{\text{prune}}(T^*)\,|\mathcal{L}(T)|}{p_{\text{grow}}(T)\,w_2(T^*)} \cdot \frac{\alpha(1 + d_\eta)^{-\beta}\big(1 - \alpha(2 + d_\eta)^{-\beta}\big)^2}{1 - \alpha(1 + d_\eta)^{-\beta}} \cdot \frac{p(r_{\eta_L} \mid \sigma^2)\,p(r_{\eta_R} \mid \sigma^2)}{p(r_\eta \mid \sigma^2)}\right\}$$

**2. Prune (Death) Move $T^* \to T$** (collapse singly-internal parent node $\eta$ at depth $d_\eta$ back into a single leaf):

$$\alpha_{\text{prune}}(T^* \to T) = \min\!\left\{1,\; \frac{p_{\text{grow}}(T)\,w_2(T^*)}{p_{\text{prune}}(T^*)\,|\mathcal{L}(T)|} \cdot \frac{1 - \alpha(1 + d_\eta)^{-\beta}}{\alpha(1 + d_\eta)^{-\beta}\big(1 - \alpha(2 + d_\eta)^{-\beta}\big)^2} \cdot \frac{p(r_\eta \mid \sigma^2)}{p(r_{\eta_L} \mid \sigma^2)\,p(r_{\eta_R} \mid \sigma^2)}\right\}$$

</div>

<div class="grid grid-cols-12 gap-3.5 mt-2 text-[0.72rem] text-slate-700 items-center">
<div class="col-span-7 card-panel p-3 space-y-1">

**Marginal Leaf Likelihood $p(r_\ell \mid \sigma^2)$** ($n_\ell$ units, $s_\ell = \sum_{i \in \ell} r_{-j,i}$, $\mu_{j\ell} \sim \mathcal{N}(0, \sigma_{\text{leaf}}^2)$):

$$\begin{aligned}
\log p(r_\ell \mid \sigma^2) &= -\frac{n_\ell}{2}\log(2\pi\sigma^2) - \frac{1}{2}\log\!\left(1 + \frac{n_\ell\sigma_{\text{leaf}}^2}{\sigma^2}\right) \\
&\quad - \frac{\|r_\ell\|_2^2}{2\sigma^2} + \frac{\sigma_{\text{leaf}}^2 s_\ell^2}{2\sigma^2(\sigma^2 + n_\ell\sigma_{\text{leaf}}^2)}
\end{aligned}$$

</div>
<div class="col-span-5 callout-blue space-y-1">

**Notation:** $|\mathcal{L}(T)|$ = number of terminal leaves in $T$; $w_2(T^*)$ = number of singly-internal ("nog") nodes in $T^*$ whose two children are both terminal leaves. Integrating out $\mu_{j\ell}$ keeps moves dimension-free!

</div>
</div>

---
routeAlias: gfr-appendix
---

<!-- Slide 40 (Appendix A2: GFR / XBART Recursive Split Sampling) -->
<div class="eyebrow">Appendix A2 · Grow-From-Root Theory</div>

# Top-Down Stochastic Cutpoint Sampling in GFR / XBART

<div class="grid grid-cols-12 gap-4 mt-2 items-center text-[0.77rem] text-slate-700">
<div class="col-span-7 card-panel p-4 space-y-2">

**Multinomial Split Selection at Node $\eta$ (Depth $d_\eta$)**

Evaluate a grid of $C$ candidate cutpoints $(v, c) \in \mathcal{C}_\eta$ alongside a **no-split null option** $\varnothing$ using the exact same integrated Gaussian marginal likelihood:

$$w(v, c) = \alpha(1 + d_\eta)^{-\beta}\,p(r_{\eta,L(v,c)} \mid \sigma^2)\,p(r_{\eta,R(v,c)} \mid \sigma^2)$$

$$w(\varnothing) = \big(1 - \alpha(1 + d_\eta)^{-\beta}\big)\,p(r_\eta \mid \sigma^2)$$

$$\Pr\big(\text{select } (v, c) \mid r_\eta\big) = \frac{w(v, c)}{w(\varnothing) + \sum_{(v', c') \in \mathcal{C}_\eta} w(v', c')}$$

</div>
<div class="col-span-5 space-y-2.5">
<div class="card-panel p-3.5 space-y-1.5">

**Why Warm-Start Needs Follow-Up MCMC**

- GFR sweeps greedily condition each top-down tree rebuild on current residuals, concentrating too tightly around one mode.
- Initializing MCMC from GFR trees (`num_gfr = 10, num_mcmc = 500+`) combines **global split discovery** with **calibrated posterior spread**.

</div>
</div>
</div>

---
routeAlias: multilevel-appendix
---

<!-- Slide 39 (Appendix A3: Hierarchical Random Effects Equations + Updated Caterpillar Plot) -->
<div class="eyebrow">Appendix A3 · Clustered Data (States, Districts, Schools, Countries)</div>

# Additive Group Random Effects in BCF

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center text-[0.75rem] text-slate-700">
<div class="col-span-5 card-panel p-3.5 space-y-2">

**Hierarchical BCF Model ($i$ in group $j = 1 \dots J$)**

$$Y_{ij} = \mu(X_{ij}, \hat{e}_{ij}) + \tau(X_{ij})Z_{ij} + b_{0j} + b_{1j}Z_{ij} + \epsilon_{ij}$$

$$\begin{pmatrix} b_{0j} \\ b_{1j} \end{pmatrix} \stackrel{\text{iid}}{\sim} \mathcal{N}(\mathbf{0}, \Sigma_b), \quad \epsilon_{ij} \sim \mathcal{N}(0, \sigma^2)$$

- **$b_{0j}$:** Group random intercept absorbing unobserved cluster-level baseline shifts.
- **$b_{1j}$:** Group random treatment slope shrinking noisy small-cluster effects $\tau(X_{ij}) + b_{1j}$ partially toward $\tau(X_{ij})$.

</div>
<div class="col-span-7 card-panel p-2 fig-col">

![25-group CATE caterpillar plot comparing BCF with Random Effects vs Forests Only](/figures/fig_app_multilevel_caterpillar.svg)

</div>
</div>

---

<!-- Slide 40 (Appendix A4: Random Effects R Implementation) -->
<div class="eyebrow">Appendix A4 · Hierarchical BCF Implementation in stochtree</div>

# Fitting Random Intercepts & Treatment Slopes (`rfx_group_ids_train`)

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center">
<div class="col-span-5 space-y-2 text-[0.75rem] text-slate-700">
<div class="card-panel p-3.5 space-y-1.5">

**General Basis Representation**

$$Y_{ij} = f(X_{ij}, Z_{ij}) + W_{ij}^\top b_j + \epsilon_{ij}, \quad b_j = \Xi\,\tilde{b}_j$$

- `"intercept_only"`: $W_{ij} = 1$
- `"intercept_plus_treatment"`: $W_{ij} = (1, Z_{ij})^\top$
- `"custom"`: arbitrary `rfx_basis_train` $W_{ij}$

</div>
<div class="callout-amber text-[0.73rem]">

Redundant multiplicative parameterization ($b_j = \Xi\,\tilde{b}_j$, Gelman et al. 2008) mixes rapidly across small and large variance regimes; `terms = "cate"` returns posterior draws of $\tau(X_{ij}) + b_{1j}$.

</div>
</div>
<div class="col-span-7">

<<< @/scripts/companion_demo.R#multilevel-bcf-appendix r

</div>
</div>

---
routeAlias: weights-appendix
---

<!-- Slide 41 (Appendix A5: Observation Weights in stochtree — No URL in Eyebrow) -->
<div class="eyebrow">Appendix A5 · Cell-Size, Precision, &amp; Survey Weights</div>

# Weighted Likelihoods via `observation_weights`

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center">
<div class="col-span-5 space-y-2 text-[0.75rem] text-slate-700">
<div class="card-panel p-3.5 space-y-2">

**Precision-Weighted Gaussian Model**

$$Y_i = f(X_i, Z_i) + \epsilon_i, \quad \epsilon_i \sim \mathcal{N}\!\left(0,\; \frac{\sigma^2}{w_i}\right)$$

**Leaf Sufficient Statistics ($w_\ell = \sum_{i \in \ell} w_i$)**

$$V_\ell = \left(\frac{1}{\sigma_{\text{leaf}}^2} + \frac{w_\ell}{\sigma^2}\right)^{-1}, \;\; m_\ell = V_\ell \frac{\sum_{i \in \ell} w_i r_{-j,i}}{\sigma^2}$$

</div>
<div class="callout-blue text-[0.73rem]">

**Three Practical Uses:** (1) Aggregated precinct/group averages with $w_i \propto n_i$; (2) Survey / IPW pseudo-likelihood weights; (3) Setting $w_i = 0$ to sample directly from the prior!

</div>
</div>
<div class="col-span-7">

<<< @/scripts/companion_demo.R#obs-weights-appendix r

</div>
</div>

---
routeAlias: heteroskedastic-appendix
---

<!-- Slide 42 (Appendix A6: Heteroskedastic Variance Forests in stochtree — No URL in Eyebrow) -->
<div class="eyebrow">Appendix A6 · Input-Dependent Noise</div>

# Heteroskedastic Variance Forests (`variance_forest_params`)

<div class="grid grid-cols-12 gap-4 mt-1.5 items-center">
<div class="col-span-6 space-y-2 text-[0.75rem] text-slate-700">
<div class="card-panel px-3 py-2 text-center">

$$Y_i \sim \mathcal{N}\!\big(f(X_i),\; \sigma^2(X_i)\big), \quad \sigma^2(X_i) = \exp\!\left(\sum_{k=1}^{m_v} h_k(X_i)\right)$$

</div>
<div class="card-panel p-2 fig-sm">

![Homoskedastic vs Heteroskedastic BART 95% predictive intervals](/figures/fig_app_heteroskedastic_intervals.svg)

</div>
</div>
<div class="col-span-6 space-y-2">

<<< @/scripts/companion_demo.R#heteroskedastic-appendix r

<div class="callout-blue text-[0.72rem]">

Conjugate Gamma priors on $\exp(h_{k\ell})$ (Murray 2021) allow exact collapsed MH updates for $\sigma^2(X_i)$ in both `bart()` and `bcf()`!

</div>
</div>
</div>

---
routeAlias: leaf-regression-appendix
---

<!-- Slide 46 (Appendix A7: Multivariate Leaf Regression Models — Arbitrary Basis Psi_i, No Code) -->
<div class="eyebrow">Appendix A7 · Treed Linear &amp; Varying-Coefficient Priors · Chipman et al. (2002); Herren et al. (2026)</div>

# Multivariate Leafwise-Regression Models

<div class="card-panel px-4 py-2.5 mt-1 space-y-1 text-[0.74rem] text-slate-700">

Replace scalar leaf constants $\mu_{j\ell} \in \mathbb{R}$ with **$k$-dimensional leaf coefficient vectors** $\beta_{j\ell} \in \mathbb{R}^k$ multiplying an arbitrary user-specified basis $\Psi_i \in \mathbb{R}^k$:

$$g_j(X_i, \Psi_i) = \sum_{\ell=1}^{L_j} \beta_{j\ell}^\top \Psi_i\,\mathbb{I}\!\big(X_i \in \mathcal{A}_{j\ell}\big), \qquad f(X_i, \Psi_i) = \sum_{j=1}^{m} g_j(X_i, \Psi_i), \qquad \beta_{j\ell} \stackrel{\text{iid}}{\sim} \mathcal{N}_k(\mathbf{0}, \Sigma_0)$$

Trees split on $X_i$ to define partitions $\mathcal{A}_{j\ell}$, while $\Psi_i$ can be **any prespecified basis vector** (built from $X_i$, treatment or running variables, time/spatial bases, or external regressors)—preserving exact **Normal–Normal collapsed marginal likelihoods** and **multivariate Gibbs leaf updates**.

</div>

<div class="grid grid-cols-3 gap-3.5 mt-2.5 text-[0.73rem] text-slate-700">
<div class="card-panel p-3.5 space-y-1.5 border-t-4 border-t-slate-700">
<div class="text-xs font-bold uppercase tracking-wider text-slate-600">Unifying BART &amp; Generalized BCF</div>

- **Constant-leaf BART:** Recovered when $\Psi_i = 1$ ($k = 1$).
- **BCF &amp; beyond:** Setting $\Psi_i = Z_i$ underlies `stochtree`'s binary &amp; continuous-exposure **BCF** forest (Woody, Carvalho, Hahn, &amp; Murray 2020), while vector $\Psi_i \in \mathbb{R}^K$ handles **multi-arm treatments** (Yeager et al. 2022).

</div>
<div class="card-panel p-3.5 space-y-1.5 border-t-4 border-t-sky-600 bg-sky-50/30">
<div class="text-xs font-bold uppercase tracking-wider text-sky-700">Heterogeneous RDDs</div>

- **Alcantara et al. (2025)** estimate covariate-moderated regression discontinuity effects around cutoff $R_i = 0$ ($Z_i = \mathbb{I}(R_i > 0)$) via the 4D leaf basis:
  $$\Psi_i = \big[1,\; Z_i R_i,\; (1 - Z_i)R_i,\; Z_i\big]^\top$$
- Fits local linear running-variable slopes on each side of the cutoff plus a moderated jump at $R_i = 0$ inside every leaf.

</div>
<div class="card-panel p-3.5 space-y-1.5 border-t-4 border-t-amber-600">
<div class="text-xs font-bold uppercase tracking-wider text-amber-700">Varying-Coefficient &amp; Custom Priors</div>

- **VC-BART &amp; targeted smoothing:** Sums over trees induce smooth covariate-varying slopes $f(X_i, \Psi_i) = \sum_{h=1}^k \tilde{\beta}_h(X_i)\Psi_{i,h}$ (Deshpande et al. 2020; Starling et al. 2020).
- **Custom samplers:** Distinct forests can carry distinct bases $\Psi_i$—or update $\Psi_i$ dynamically within MCMC sweeps.

</div>
</div>
