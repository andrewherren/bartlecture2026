<template>
  <div class="space-y-3 mt-2 select-none">
    <!-- Sum of m Trees Visual Banner Highlighting Tree j -->
    <div class="card-panel px-4 py-3.5">
      <svg viewBox="0 0 820 186" class="w-full h-auto overflow-visible">
        <defs>
          <marker id="seq-arr" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
            <path d="M 0 1.5 L 8.5 5 L 0 8.5 z" fill="#0284C7" />
          </marker>
        </defs>

        <!-- Sequential sweep arrow across top -->
        <line x1="65" y1="14" x2="755" y2="14" stroke="#BAE6FD" stroke-width="2" marker-end="url(#seq-arr)" />
        <rect x="275" y="3" width="270" height="20" rx="10" fill="#F0F9FF" stroke="#7DD3FC" stroke-width="1.2" />
        <text x="410" y="13.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; font-weight: 700; fill: #0369A1">
          Sequential Sweep Across Ensemble: j = 1 &rarr; 2 &rarr; &hellip; &rarr; m
        </text>

        <!-- TREE 1 (Dimmed / Held Fixed) -->
        <g transform="translate(26, 48)" opacity="0.46">
          <text x="58" y="4" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10.5px; font-weight: 700; fill: #475569">Tree 1</text>
          <line x1="52" y1="28" x2="26" y2="58" stroke="#64748B" stroke-width="1.8" />
          <line x1="64" y1="28" x2="90" y2="58" stroke="#64748B" stroke-width="1.8" />
          <rect x="28" y="12" width="60" height="20" rx="4" fill="#F1F5F9" stroke="#64748B" stroke-width="1.4" />
          <text x="58" y="22.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; font-weight: 700; fill: #334155">X₁ &le; 0.3</text>
          <line x1="21" y1="70" x2="8" y2="96" stroke="#64748B" stroke-width="1.8" />
          <line x1="31" y1="70" x2="44" y2="96" stroke="#64748B" stroke-width="1.8" />
          <rect x="2" y="54" width="52" height="19" rx="4" fill="#F1F5F9" stroke="#64748B" stroke-width="1.4" />
          <text x="28" y="64" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.5px; font-weight: 700; fill: #334155">X₂ &le; 0.5</text>
          <circle cx="7" cy="105" r="10.5" fill="#FFF" stroke="#475569" stroke-width="1.5" />
          <circle cx="46" cy="105" r="10.5" fill="#FFF" stroke="#475569" stroke-width="1.5" />
          <circle cx="92" cy="65" r="10.5" fill="#FFF" stroke="#475569" stroke-width="1.5" />
          <text x="58" y="130" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.5px; font-weight: 600; fill: #475569">Held fixed</text>
        </g>

        <!-- + ... + -->
        <text x="166" y="106" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 20px; font-weight: 700; fill: #94A3B8">+</text>
        <text x="214" y="106" text-anchor="middle" style="font-family: Georgia, serif; font-size: 24px; font-weight: 700; fill: #64748B">&hellip;</text>
        <text x="262" y="106" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 20px; font-weight: 700; fill: #94A3B8">+</text>

        <!-- HIGHLIGHTED TREE j (Active Sampling Target) -->
        <g transform="translate(292, 38)">
          <rect x="0" y="0" width="236" height="142" rx="10" fill="#F0F9FF" stroke="#0284C7" stroke-width="2.2" stroke-dasharray="6,3.5" />
          <rect x="44" y="-9" width="148" height="20" rx="10" fill="#0284C7" />
          <text x="118" y="1.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; font-weight: 700; fill: #FFFFFF">
            Sampling Target: Tree j
          </text>

          <line x1="108" y1="42" x2="68" y2="78" stroke="#0F2942" stroke-width="2.2" stroke-linecap="round" />
          <line x1="128" y1="42" x2="168" y2="78" stroke="#0F2942" stroke-width="2.2" stroke-linecap="round" />
          <rect x="78" y="22" width="80" height="24" rx="5" fill="#FFFFFF" stroke="#0284C7" stroke-width="1.9" />
          <text x="118" y="34.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-size: 11.5px; font-weight: 700; fill: #0F2942">
            X₁ &le; 0.52
          </text>

          <g transform="translate(64, 92)">
            <circle r="15.5" fill="#FEF3C7" stroke="#D97706" stroke-width="2" />
            <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 12.5px; fill: #92400E">&mu;<tspan dy="2.5" style="font-size: 8.5px">j1</tspan></text>
          </g>
          <g transform="translate(172, 92)">
            <circle r="15.5" fill="#FEF3C7" stroke="#D97706" stroke-width="2" />
            <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 12.5px; fill: #92400E">&mu;<tspan dy="2.5" style="font-size: 8.5px">j2</tspan></text>
          </g>

          <text x="118" y="128" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; font-weight: 700; fill: #0369A1">
            Update (T<tspan dy="2" style="font-size: 8px">j</tspan><tspan dy="-2">, M</tspan><tspan dy="2" style="font-size: 8px">j</tspan><tspan dy="-2">) given other m &minus; 1 trees!</tspan>
          </text>
        </g>

        <!-- + ... + -->
        <text x="558" y="106" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 20px; font-weight: 700; fill: #94A3B8">+</text>
        <text x="606" y="106" text-anchor="middle" style="font-family: Georgia, serif; font-size: 24px; font-weight: 700; fill: #64748B">&hellip;</text>
        <text x="654" y="106" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 20px; font-weight: 700; fill: #94A3B8">+</text>

        <!-- TREE m (Dimmed / Held Fixed) -->
        <g transform="translate(684, 48)" opacity="0.46">
          <text x="56" y="4" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10.5px; font-weight: 700; fill: #475569">Tree m</text>
          <line x1="50" y1="28" x2="22" y2="58" stroke="#64748B" stroke-width="1.8" />
          <line x1="62" y1="28" x2="88" y2="58" stroke="#64748B" stroke-width="1.8" />
          <rect x="26" y="12" width="60" height="20" rx="4" fill="#F1F5F9" stroke="#64748B" stroke-width="1.4" />
          <text x="56" y="22.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; font-weight: 700; fill: #334155">X₃ &le; 0.6</text>
          <circle cx="20" cy="65" r="10.5" fill="#FFF" stroke="#475569" stroke-width="1.5" />
          <line x1="83" y1="70" x2="70" y2="96" stroke="#64748B" stroke-width="1.8" />
          <line x1="93" y1="70" x2="106" y2="96" stroke="#64748B" stroke-width="1.8" />
          <rect x="62" y="54" width="52" height="19" rx="4" fill="#F1F5F9" stroke="#64748B" stroke-width="1.4" />
          <text x="88" y="64" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.5px; font-weight: 700; fill: #334155">X₄ &le; 0.4</text>
          <circle cx="68" cy="105" r="10.5" fill="#FFF" stroke="#475569" stroke-width="1.5" />
          <circle cx="108" cy="105" r="10.5" fill="#FFF" stroke="#475569" stroke-width="1.5" />
          <text x="56" y="130" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.5px; font-weight: 600; fill: #475569">Held fixed</text>
        </g>
      </svg>
    </div>

    <!-- Explanatory Plates Below -->
    <div class="grid grid-cols-2 gap-4 text-[0.76rem] text-slate-700">
      <div class="card-panel p-3.5 space-y-1 border-l-4 border-l-slate-700">
        <div class="font-bold text-slate-900">Why Sample Sequentially Instead of All at Once?</div>
        <div>
          Proposing joint moves across all <i>m</i> = 200 trees simultaneously lives in an astronomically large space where random proposals would virtually never be accepted.
        </div>
      </div>
      <div class="card-panel p-3.5 space-y-1 border-l-4 border-l-sky-600 bg-sky-50/30">
        <div class="font-bold text-sky-900">Gibbs Coordinate Sweep ("Bayesian Backfitting")</div>
        <div>
          Conditioning on all trees <i>k</i> &ne; <i>j</i> reduces updating <b>Tree <i>j</i></b> to a simple <b>single-tree Bayesian regression</b> on the partial residual left unexplained by the rest of the forest!
        </div>
      </div>
    </div>
  </div>
</template>
