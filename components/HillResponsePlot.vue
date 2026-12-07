<script setup lang="ts">
// Hill (2011) single-surface response modeling illustration:
// Single covariate X in [0, 1], overlapping control (Z=0) and treated (Z=1) points,
// treated curve above control curve, dotted f(X, 1) and f(X, 0) curves,
// and treatment effect tau(X) = f(X, 1) - f(X, 0) widening in X.
const w = 380
const h = 212
const padL = 42
const padR = 16
const padT = 26
const padB = 32
const pw = w - padL - padR
const ph = h - padT - padB

function f0(x: number) {
  return 0.10 + 0.42 / (1 + Math.exp(-6.2 * (x - 0.50)))
}

function tauX(x: number) {
  return 0.13 + 0.22 * x
}

function f1(x: number) {
  return f0(x) + tauX(x)
}

function sx(x: number) {
  return padL + x * pw
}

function sy(y: number) {
  return padT + (1 - y) * ph
}

const curve0 = Array.from({ length: 50 }, (_, i) => {
  const x = i / 49
  return `${i === 0 ? 'M' : 'L'} ${sx(x).toFixed(1)} ${sy(f0(x)).toFixed(1)}`
}).join(' ')

const curve1 = Array.from({ length: 50 }, (_, i) => {
  const x = i / 49
  return `${i === 0 ? 'M' : 'L'} ${sx(x).toFixed(1)} ${sy(f1(x)).toFixed(1)}`
}).join(' ')

// Broadly overlapping control (Z=0) and treated (Z=1) observations across X
const controlPts = Array.from({ length: 26 }, (_, i) => {
  const x = 0.05 + ((i * 0.63 + 0.11) % 1) * 0.84
  const jitter = Math.sin(i * 2.9 + 0.4) * 0.038
  return { x: sx(x), y: sy(f0(x) + jitter) }
})

const treatedPts = Array.from({ length: 26 }, (_, i) => {
  const x = 0.12 + ((i * 0.59 + 0.27) % 1) * 0.83
  const jitter = Math.cos(i * 3.1 + 0.2) * 0.038
  return { x: sx(x), y: sy(f1(x) + jitter) }
})

const xLo = 0.24
const xHi = 0.78
</script>

<template>
  <svg :viewBox="`0 0 ${w} ${h}`" class="w-full h-auto select-none">
    <defs>
      <marker id="hill-arr" viewBox="0 0 10 10" refX="5" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse">
        <path d="M 0 1.5 L 8.5 5 L 0 8.5 z" fill="#D97706" />
      </marker>
    </defs>

    <!-- Gridlines -->
    <line :x1="padL" :y1="sy(0.25)" :x2="w - padR" :y2="sy(0.25)" stroke="#E2E8F0" stroke-width="1" />
    <line :x1="padL" :y1="sy(0.55)" :x2="w - padR" :y2="sy(0.55)" stroke="#E2E8F0" stroke-width="1" />
    <line :x1="padL" :y1="sy(0.85)" :x2="w - padR" :y2="sy(0.85)" stroke="#E2E8F0" stroke-width="1" />

    <!-- Axes -->
    <line :x1="padL" :y1="padT" :x2="padL" :y2="h - padB" stroke="#475569" stroke-width="1.5" />
    <line :x1="padL" :y1="h - padB" :x2="w - padR" :y2="h - padB" stroke="#475569" stroke-width="1.5" />

    <!-- Scatter points -->
    <circle v-for="(p, i) in controlPts" :key="`hc-${i}`" :cx="p.x" :cy="p.y" r="3.2" fill="#94A3B8" opacity="0.82" />
    <circle v-for="(p, i) in treatedPts" :key="`ht-${i}`" :cx="p.x" :cy="p.y" r="3.3" fill="#0284C7" opacity="0.88" />

    <!-- Dotted fitted response surfaces f(x, 0) and f(x, 1) -->
    <path :d="curve0" fill="none" stroke="#334155" stroke-width="2.4" stroke-dasharray="4.5,3" />
    <path :d="curve1" fill="none" stroke="#0369A1" stroke-width="2.6" stroke-dasharray="4.5,3" />

    <!-- Widening vertical CATE arrows at xLo and xHi -->
    <line
      :x1="sx(xLo)" :y1="sy(f0(xLo)) - 3"
      :x2="sx(xLo)" :y2="sy(f1(xLo)) + 3"
      stroke="#D97706" stroke-width="2.2"
      marker-start="url(#hill-arr)" marker-end="url(#hill-arr)"
    />
    <line
      :x1="sx(xHi)" :y1="sy(f0(xHi)) - 3"
      :x2="sx(xHi)" :y2="sy(f1(xHi)) + 3"
      stroke="#D97706" stroke-width="2.4"
      marker-start="url(#hill-arr)" marker-end="url(#hill-arr)"
    />

    <!-- Label badge for tau(x) = f(x,1) - f(x,0) -->
    <rect
      :x="sx(xHi) - 118" :y="(sy(f0(xHi)) + sy(f1(xHi))) / 2 - 11"
      width="112" height="22" rx="5" fill="#FFFBEB" stroke="#F59E0B" stroke-width="1.3"
    />
    <text
      :x="sx(xHi) - 62" :y="(sy(f0(xHi)) + sy(f1(xHi))) / 2"
      text-anchor="middle" dominant-baseline="central"
      style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 10.5px; font-weight: 700; fill: #92400E"
    >
      &tau;(x) = f(x, 1) &minus; f(x, 0)
    </text>

    <!-- Legend at top -->
    <g :transform="`translate(${padL + 6}, 6)`">
      <circle cx="5" cy="6" r="3.4" fill="#0284C7" />
      <line x1="12" y1="6" x2="26" y2="6" stroke="#0369A1" stroke-width="2.3" stroke-dasharray="3.5,2" />
      <text x="30" y="9.5" style="font-size: 10px; font-weight: 700; fill: #0369A1; font-family: Avenir Next, Inter, sans-serif">
        Treated f(X, 1)
      </text>

      <circle cx="128" cy="6" r="3.4" fill="#94A3B8" />
      <line x1="135" y1="6" x2="149" y2="6" stroke="#334155" stroke-width="2.2" stroke-dasharray="3.5,2" />
      <text x="153" y="9.5" style="font-size: 10px; font-weight: 600; fill: #334155; font-family: Avenir Next, Inter, sans-serif">
        Control f(X, 0)
      </text>
    </g>

    <!-- Axis Labels -->
    <text :x="padL + pw / 2" :y="h - 7" text-anchor="middle" style="font-size: 11px; font-weight: 600; fill: #334155; font-family: Avenir Next, Inter, sans-serif">
      Covariate X
    </text>
    <text x="13" :y="padT + ph / 2" text-anchor="middle" :transform="`rotate(-90, 13, ${padT + ph / 2})`" style="font-size: 11px; font-weight: 600; fill: #334155; font-family: Avenir Next, Inter, sans-serif">
      Outcome Y
    </text>
  </svg>
</template>
