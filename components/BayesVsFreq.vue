<script setup lang="ts">
// Visual comparison of 1-parameter Frequentist vs. Bayesian generative inference
// Parameter axis theta in [0, 1] mapped to SVG x in [32, 356]
const x0 = 32
const pw = 324
const yBase = 114
const xs = Array.from({ length: 81 }, (_, i) => i / 80)

function sx(t: number) {
  return x0 + t * pw
}

function gauss(t: number, mu: number, sd: number, peakH: number) {
  return peakH * Math.exp(-0.5 * ((t - mu) / sd) ** 2)
}

// Left: Frequentist log-likelihood curve peaking at theta_hat = 0.66
const mleT = 0.66
const freqCurve = xs
  .map((t, i) => {
    const val = gauss(t, mleT, 0.23, 82)
    return `${i === 0 ? 'M' : 'L'} ${sx(t).toFixed(1)} ${(yBase - val).toFixed(1)}`
  })
  .join(' ')

// Right: Prior (mu=0.35, sd=0.17), Likelihood (mu=0.68, sd=0.12), Posterior (mu=0.58, sd=0.095)
const priorPath = xs
  .map((t, i) => `${i === 0 ? 'M' : 'L'} ${sx(t).toFixed(1)} ${(yBase - gauss(t, 0.34, 0.16, 54)).toFixed(1)}`)
  .join(' ')

const likPath = xs
  .map((t, i) => `${i === 0 ? 'M' : 'L'} ${sx(t).toFixed(1)} ${(yBase - gauss(t, 0.70, 0.12, 68)).toFixed(1)}`)
  .join(' ')

const postMu = 0.57
const postSd = 0.095
const postPath = xs
  .map((t, i) => `${i === 0 ? 'M' : 'L'} ${sx(t).toFixed(1)} ${(yBase - gauss(t, postMu, postSd, 88)).toFixed(1)}`)
  .join(' ')

// Shaded 95% credible interval [postMu - 1.96*postSd, postMu + 1.96*postSd]
const ciLo = postMu - 1.85 * postSd
const ciHi = postMu + 1.85 * postSd
const ciXs = Array.from({ length: 41 }, (_, i) => ciLo + (i / 40) * (ciHi - ciLo))
const postArea = [
  `M ${sx(ciLo).toFixed(1)} ${yBase}`,
  ...ciXs.map((t) => `L ${sx(t).toFixed(1)} ${(yBase - gauss(t, postMu, postSd, 88)).toFixed(1)}`),
  `L ${sx(ciHi).toFixed(1)} ${yBase}`,
  'Z',
].join(' ')
</script>

<template>
  <div class="space-y-3 mt-1.5 select-none">
    <div class="grid grid-cols-2 gap-4 text-[0.75rem] text-slate-700">
      <!-- Left: Frequentist -->
      <div class="card-panel p-3.5 space-y-2 border-t-4 border-t-slate-600">
        <div class="text-xs font-bold uppercase tracking-wider text-slate-600">
          1. Frequentist Fit · Point Estimate and Standard Error
        </div>

        <svg viewBox="0 0 384 142" class="w-full h-auto bg-slate-50/70 rounded border border-slate-200">
          <!-- Axis -->
          <line :x1="x0" :y1="yBase" :x2="x0 + pw" :y2="yBase" stroke="#64748B" stroke-width="1.4" />
          <text :x="x0 + pw / 2" y="135" text-anchor="middle" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 11px; fill: #334155">
            Parameter &theta; (treated as fixed & unknown)
          </text>

          <!-- Objective / Log-likelihood -->
          <path :d="freqCurve" fill="none" stroke="#475569" stroke-width="2.1" />
          <text :x="sx(0.35)" y="44" text-anchor="end" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.5px; font-weight: 600; fill: #475569">
            Objective &ell;(&theta;; Y)
          </text>

          <!-- Point estimate pin -->
          <line :x1="sx(mleT)" y1="30" :x2="sx(mleT)" :y2="yBase" stroke="#D97706" stroke-width="2.3" stroke-dasharray="3.5,2.5" />
          <circle :cx="sx(mleT)" cy="30" r="4.2" fill="#D97706" />
          <text :x="sx(mleT) + 8" y="27" style="font-family: Georgia, Charter, serif; font-weight: 700; font-size: 11px; fill: #B45309">
            &theta;&#x0302; (point estimate)
          </text>

          <!-- SE bar -->
          <line :x1="sx(mleT - 0.16)" y1="96" :x2="sx(mleT + 0.16)" y2="96" stroke="#B45309" stroke-width="2.4" />
          <line :x1="sx(mleT - 0.16)" y1="91" :x2="sx(mleT - 0.16)" y2="101" stroke="#B45309" stroke-width="2" />
          <line :x1="sx(mleT + 0.16)" y1="91" :x2="sx(mleT + 0.16)" y2="101" stroke="#B45309" stroke-width="2" />
          <text :x="sx(mleT)" y="86" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9px; font-weight: 600; fill: #92400E">
            Standard error over hypothetical repeated Y
          </text>
        </svg>

        <ul class="list-disc pl-4 space-y-1 leading-snug">
          <li>Maximizes objective / likelihood with respect to <b>&theta;</b>.</li>
          <li>Uncertainty relies on "repeated sampling" motivation.</li>
        </ul>
      </div>

      <!-- Right: Bayesian Generative -->
      <div class="card-panel p-3.5 space-y-2 border-t-4 border-t-sky-600 bg-sky-50/25">
        <div class="text-xs font-bold uppercase tracking-wider text-sky-700">
          2. Bayesian Fit · Generative Model <span class="normal-case font-serif italic">p(Y, &theta;) = p(Y | &theta;) p(&theta;)</span>
        </div>

        <svg viewBox="0 0 384 142" class="w-full h-auto bg-white rounded border border-sky-200">
          <!-- Shaded 95% posterior credible region -->
          <path :d="postArea" fill="#0284C7" opacity="0.20" />

          <!-- Axis -->
          <line :x1="x0" :y1="yBase" :x2="x0 + pw" :y2="yBase" stroke="#64748B" stroke-width="1.4" />
          <text :x="x0 + pw / 2" y="135" text-anchor="middle" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 11px; fill: #0F2942">
            Posterior distribution p(&theta; | Y) conditioned on observed Y
          </text>

          <!-- Prior & Likelihood -->
          <path :d="priorPath" fill="none" stroke="#64748B" stroke-width="1.9" stroke-dasharray="5,3" />
          <path :d="likPath" fill="none" stroke="#D97706" stroke-width="1.9" stroke-dasharray="2.5,2.5" />

          <!-- Posterior -->
          <path :d="postPath" fill="none" stroke="#0284C7" stroke-width="2.6" />

          <!-- Labels -->
          <text :x="sx(0.20)" y="52" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.5px; font-weight: 700; fill: #475569">
            Prior p(&theta;)
          </text>
          <text :x="sx(0.84)" y="44" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.5px; font-weight: 700; fill: #B45309">
            Likelihood p(Y|&theta;)
          </text>
          <text :x="sx(postMu)" y="18" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; font-weight: 700; fill: #0369A1">
            Posterior p(&theta; | Y) &amp; 95% Credible Interval
          </text>
        </svg>

        <ul class="list-disc pl-4 space-y-1 leading-snug">
          <li><b>p(&theta;) regularizes directly</b>—pulling noisy estimates toward prior.</li>
          <li><b>Full distribution of draws &theta;<sup>(s)</sup></b> gives finite-sample uncertainty for &theta; and any downstream quantity.</li>
        </ul>
      </div>
    </div>

    <div class="callout-blue text-[0.75rem]">
      <b>What makes it "generative"?</b> Specifying both <b>prior p(&theta;)</b> and <b>likelihood p(Y | &theta;)</b> defines a complete data-generating process—letting us audit implied prior / prior predictive distribution <i>before</i> seeing data.
    </div>
  </div>
</template>
