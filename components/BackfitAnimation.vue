<script setup lang="ts">
import { computed } from 'vue'

const props = withDefaults(defineProps<{
  step?: number
}>(), {
  step: 0,
})

const cur = computed(() => Math.min(Math.max(props.step ?? 0, 0), 3))

const stages = [
  {
    badgeHtml: 'Start of Sweep &middot; Current Tree <i>T<sub>j</sub></i><sup>(<i>t</i>)</sup>',
    titleHtml: 'Ensemble Sums <i>m</i> Shallow Trees; Focus on Tree <i>j</i>',
    descHtml: 'At iteration <i>t</i>, tree <i>j</i> currently splits once on <i>X</i><sub>1</sub> &le; 0.52 with leaf parameters &mu;<sub>1</sub> and &mu;<sub>2</sub>.',
  },
  {
    badgeHtml: 'Step 1 &middot; Partial Residual Target <i>r</i><sub>&minus;<i>j</i></sub>',
    titleHtml: 'Hold the Other <i>m</i> &minus; 1 Trees Fixed',
    descHtml: 'Subtract all other <i>m</i> &minus; 1 trees from <i>Y</i> so tree <i>j</i> sees a clean single-tree regression problem on <i>r</i><sub>&minus;<i>j</i></sub>.',
  },
  {
    badgeHtml: 'Step 2 &middot; Metropolis&ndash;Hastings Tree Proposal <i>T<sub>j</sub></i><sup>*</sup>',
    titleHtml: 'Propose a Local Grow or Prune Move on Tree <i>j</i>',
    descHtml: 'Randomly propose splitting a leaf (Grow) or collapsing a split (Prune), then accept or reject <i>T<sub>j</sub></i><sup>*</sup> via Metropolis&ndash;Hastings based on how well the data and tree prior support the move (exact ratios in Appendix A1).',
  },
  {
    badgeHtml: 'Step 3 &middot; Accept Split &amp; Gibbs Draw Leaves',
    titleHtml: 'Sample Fresh Leaf Values <i>M<sub>j</sub></i><sup>(<i>t</i>+1)</sup> Given Accepted Tree',
    descHtml: 'Once <i>T<sub>j</sub></i><sup>(<i>t</i>+1)</sup> is accepted (or retained), draw every terminal leaf mean independently from its posterior normal.',
  },
]
</script>

<template>
  <div class="grid grid-cols-12 gap-4 items-center mt-1.5">
    <!-- Left: Morphing Tree SVG -->
    <div class="col-span-5 card-panel p-3.5 flex flex-col items-center">
      <div class="flex items-center gap-1.5 mb-2">
        <span
          v-for="s in [0, 1, 2, 3]"
          :key="s"
          class="px-2 py-0.5 rounded-full text-[0.65rem] font-mono font-semibold transition-all duration-200"
          :class="cur === s ? 'bg-sky-700 text-white shadow-sm' : 'bg-slate-100 text-slate-400'"
        >
          {{ s === 0 ? 'Init' : `Step ${s}` }}
        </span>
      </div>

      <svg viewBox="0 0 280 198" class="w-full h-auto select-none overflow-visible">
        <!-- Residual target banner on Step 1+ -->
        <g v-if="cur >= 1">
          <rect
            x="68" y="2" width="144" height="22" rx="11"
            :fill="cur === 1 ? '#FEF3C7' : '#F1F5F9'"
            :stroke="cur === 1 ? '#D97706' : '#CBD5E1'"
            stroke-width="1.4"
          />
          <text
            x="140" y="13" text-anchor="middle" dominant-baseline="central"
            style="font-family: Avenir Next, Inter, sans-serif; font-size: 10.5px; font-weight: 700"
            :fill="cur === 1 ? '#92400E' : '#475569'"
          >
            Target: Partial Residual <tspan style="font-family: Georgia, Charter, serif; font-style: italic">r</tspan><tspan dy="2.5" style="font-size: 8px">&minus;j</tspan>
          </text>
        </g>

        <!-- Edges from root -->
        <line x1="130" y1="56" x2="76" y2="96" stroke="#334155" stroke-width="2" stroke-linecap="round" />
        <line x1="150" y1="56" x2="204" y2="96" stroke="#334155" stroke-width="2" stroke-linecap="round" />

        <!-- Root internal node -->
        <g transform="translate(140, 44)">
          <rect x="-40" y="-13" width="80" height="26" rx="6" fill="#F1F5F9" stroke="#64748B" stroke-width="1.6" />
          <text
            text-anchor="middle" dominant-baseline="central"
            style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 12px; fill: #0F2942"
          >
            X₁ ≤ 0.52
          </text>
        </g>

        <!-- Left Leaf (mu_1) -->
        <g transform="translate(70, 112)">
          <circle
            r="18"
            :fill="cur === 3 ? '#FEF3C7' : cur === 1 ? '#FFFBEB' : '#FFFFFF'"
            :stroke="cur === 3 ? '#D97706' : '#0F2942'"
            :stroke-width="cur === 3 ? 2.5 : 1.8"
          />
          <text
            text-anchor="middle" dominant-baseline="central"
            style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 13.5px"
            :fill="cur === 3 ? '#92400E' : '#0F2942'"
          >
            {{ cur === 3 ? 'μ₁*' : 'μ₁' }}
          </text>
        </g>

        <!-- Right side at Steps 0 & 1: Leaf mu_2 -->
        <g v-if="cur <= 1" transform="translate(210, 112)">
          <circle
            r="18"
            :fill="cur === 1 ? '#FFFBEB' : '#FFFFFF'"
            :stroke="cur === 1 ? '#D97706' : '#0F2942'"
            stroke-width="1.8"
          />
          <text
            text-anchor="middle" dominant-baseline="central"
            style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 13.5px; fill: #0F2942"
          >
            μ₂
          </text>
        </g>

        <!-- Right side at Steps 2 & 3: Split node X3 <= 0.40 + two child leaves -->
        <g v-else>
          <!-- Child edges -->
          <line
            x1="200" y1="124" x2="164" y2="160"
            :stroke="cur === 2 ? '#0284C7' : '#334155'"
            :stroke-width="cur === 2 ? 2.3 : 2.0"
            :stroke-dasharray="cur === 2 ? '5,3' : undefined"
            stroke-linecap="round"
          />
          <line
            x1="220" y1="124" x2="252" y2="160"
            :stroke="cur === 2 ? '#0284C7' : '#334155'"
            :stroke-width="cur === 2 ? 2.3 : 2.0"
            :stroke-dasharray="cur === 2 ? '5,3' : undefined"
            stroke-linecap="round"
          />

          <!-- New internal split node -->
          <g transform="translate(210, 112)">
            <rect
              x="-38" y="-13" width="76" height="26" rx="6"
              :fill="cur === 2 ? '#E0F2FE' : '#F1F5F9'"
              :stroke="cur === 2 ? '#0284C7' : '#0F2942'"
              :stroke-width="cur === 2 ? 2.2 : 1.7"
              :stroke-dasharray="cur === 2 ? '4,2.5' : undefined"
            />
            <text
              text-anchor="middle" dominant-baseline="central"
              style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 11.5px"
              :fill="cur === 2 ? '#0369A1' : '#0F2942'"
            >
              X₃ ≤ 0.40
            </text>
          </g>

          <!-- New Left Child Leaf -->
          <g transform="translate(160, 174)">
            <circle
              r="17"
              :fill="cur === 2 ? '#F0F9FF' : '#FEF3C7'"
              :stroke="cur === 2 ? '#0284C7' : '#D97706'"
              :stroke-width="2.3"
              :stroke-dasharray="cur === 2 ? '4,2.5' : undefined"
            />
            <text
              text-anchor="middle" dominant-baseline="central"
              style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12.5px"
              :fill="cur === 2 ? '#0369A1' : '#92400E'"
            >
              {{ cur === 2 ? 'μ₂L' : 'μ₂L*' }}
            </text>
          </g>

          <!-- New Right Child Leaf -->
          <g transform="translate(255, 174)">
            <circle
              r="17"
              :fill="cur === 2 ? '#F0F9FF' : '#FEF3C7'"
              :stroke="cur === 2 ? '#0284C7' : '#D97706'"
              :stroke-width="2.3"
              :stroke-dasharray="cur === 2 ? '4,2.5' : undefined"
            />
            <text
              text-anchor="middle" dominant-baseline="central"
              style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12.5px"
              :fill="cur === 2 ? '#0369A1' : '#92400E'"
            >
              {{ cur === 2 ? 'μ₂R' : 'μ₂R*' }}
            </text>
          </g>
        </g>
      </svg>

      <div class="text-[0.70rem] text-slate-500 mt-1 text-center">
        <span v-if="cur === 0">Tree <i>j</i> at start of backfitting sweep</span>
        <span v-else-if="cur === 1">Residual <i>r</i><sub>−<i>j</i></sub> isolates signal unexplained by other trees</span>
        <span v-else-if="cur === 2">Dashed blue = proposed Grow split evaluated via Metropolis–Hastings</span>
        <span v-else>Amber leaves = fresh normal Gibbs draws given accepted split</span>
      </div>
    </div>

    <!-- Right: Synchronized Equation & Step Walkthrough -->
    <div class="col-span-7 space-y-2.5 text-[0.79rem] text-slate-700">
      <div class="card-panel p-4 border-l-4 border-l-sky-700 space-y-2">
        <div class="text-[0.70rem] font-bold uppercase tracking-wider text-sky-700" v-html="stages[cur].badgeHtml" />
        <div class="text-[0.95rem] font-bold text-slate-900" v-html="stages[cur].titleHtml" />

        <!-- Synchronized Math Display (Build-Time KaTeX Slots) -->
        <div class="bg-slate-50 border border-slate-200 rounded-lg px-3 py-1.5 text-[0.84rem] text-slate-900 text-center">
          <slot :name="`eq${cur}`" />
        </div>

        <p class="text-[0.78rem] text-slate-600 leading-snug" v-html="stages[cur].descHtml" />
      </div>

      <!-- Compact 3-Step Roadmap Strip -->
      <div class="grid grid-cols-3 gap-2 text-[0.71rem]">
        <div
          class="p-2 rounded border transition-all"
          :class="cur === 1 ? 'bg-amber-50 border-amber-300 font-semibold text-slate-900' : 'bg-white border-slate-200 text-slate-500'"
        >
          1. Compute partial residual <i>r</i><sub>−<i>j</i></sub>
        </div>
        <div
          class="p-2 rounded border transition-all"
          :class="cur === 2 ? 'bg-sky-50 border-sky-300 font-semibold text-slate-900' : 'bg-white border-slate-200 text-slate-500'"
        >
          2. MH accept/reject on <i>T<sub>j</sub></i><sup>*</sup>
        </div>
        <div
          class="p-2 rounded border transition-all"
          :class="cur === 3 ? 'bg-amber-50 border-amber-300 font-semibold text-slate-900' : 'bg-white border-slate-200 text-slate-500'"
        >
          3. Gibbs draw leaf means <i>M<sub>j</sub></i>
        </div>
      </div>
    </div>
  </div>
</template>
