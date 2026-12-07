<template>
  <div class="grid grid-cols-12 gap-4 mt-1.5 items-center select-none">
    <!-- Left: Annotated Decision Tree Diagram (ACIC 2024 style) -->
    <div class="col-span-7 card-panel p-3.5">
      <div class="text-xs font-bold uppercase tracking-wider text-slate-600 mb-1">
        1. Tree Terminology (Nodes, Splits, Branches, &amp; Leaves)
      </div>
      <svg viewBox="0 0 450 226" class="w-full h-auto overflow-visible">
        <defs>
          <marker id="ta-arr-slate" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5.5" markerHeight="5.5" orient="auto-start-reverse">
            <path d="M 0 1.5 L 8.5 5 L 0 8.5 z" fill="#64748B" />
          </marker>
          <marker id="ta-arr-sky" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5.5" markerHeight="5.5" orient="auto-start-reverse">
            <path d="M 0 1.5 L 8.5 5 L 0 8.5 z" fill="#0284C7" />
          </marker>
          <marker id="ta-arr-amber" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5.5" markerHeight="5.5" orient="auto-start-reverse">
            <path d="M 0 1.5 L 8.5 5 L 0 8.5 z" fill="#D97706" />
          </marker>
        </defs>

        <!-- Branches from Root (142, 34) to Left Split (76, 108) and Right Leaf a3 (208, 108) -->
        <line x1="130" y1="48" x2="84" y2="94" stroke="#334155" stroke-width="2.2" stroke-linecap="round" />
        <line x1="154" y1="48" x2="198" y2="92" stroke="#334155" stroke-width="2.2" stroke-linecap="round" />
        <text x="95" y="68" text-anchor="end" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.5px; font-weight: 700; fill: #0369A1">True</text>
        <text x="190" y="66" text-anchor="start" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.5px; font-weight: 700; fill: #B45309">False</text>

        <!-- Branches from Left Split (76, 108) to Leaf a1 (34, 184) and Leaf a2 (118, 184) -->
        <line x1="66" y1="122" x2="40" y2="165" stroke="#334155" stroke-width="2.2" stroke-linecap="round" />
        <line x1="86" y1="122" x2="112" y2="165" stroke="#334155" stroke-width="2.2" stroke-linecap="round" />

        <!-- Root Node (depth d = 0): X1 <= 0.3 -->
        <rect x="98" y="20" width="88" height="28" rx="6" fill="#E0F2FE" stroke="#0284C7" stroke-width="2" />
        <text x="142" y="34.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 12.5px; fill: #0F2942">
          X₁ &le; 0.3
        </text>

        <!-- Internal Split Node (depth d = 1): X2 <= 0.5 -->
        <rect x="32" y="94" width="88" height="28" rx="6" fill="#F1F5F9" stroke="#475569" stroke-width="1.8" />
        <text x="76" y="108.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 12.5px; fill: #0F2942">
          X₂ &le; 0.5
        </text>

        <!-- Leaf Node a3 (208, 108) -->
        <g transform="translate(208, 108)">
          <circle r="18" fill="#FFFBEB" stroke="#D97706" stroke-width="2.1" />
          <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 14px; fill: #92400E">&mu;₃</text>
        </g>

        <!-- Leaf Node a1 (34, 184) -->
        <g transform="translate(34, 184)">
          <circle r="18" fill="#FFFBEB" stroke="#D97706" stroke-width="2.1" />
          <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 14px; fill: #92400E">&mu;₁</text>
        </g>

        <!-- Leaf Node a2 (118, 184) -->
        <g transform="translate(118, 184)">
          <circle r="18" fill="#FFFBEB" stroke="#D97706" stroke-width="2.1" />
          <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 14px; fill: #92400E">&mu;₂</text>
        </g>

        <!-- Annotations on the Right Side of the Tree -->
        <!-- 1. Root Node -->
        <line x1="258" y1="30" x2="192" y2="33" stroke="#0284C7" stroke-width="1.5" stroke-dasharray="3.5,2.5" marker-end="url(#ta-arr-sky)" />
        <text x="264" y="27" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 11px; fill: #0369A1">
          Root node (depth d = 0)
        </text>
        <text x="264" y="41" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; fill: #475569">
          Top entry rule of the tree
        </text>

        <!-- 2. Split Nodes & Branches -->
        <line x1="258" y1="78" x2="180" y2="75" stroke="#64748B" stroke-width="1.5" stroke-dasharray="3.5,2.5" marker-end="url(#ta-arr-slate)" />
        <line x1="258" y1="86" x2="126" y2="105" stroke="#64748B" stroke-width="1.5" stroke-dasharray="3.5,2.5" marker-end="url(#ta-arr-slate)" />
        <text x="264" y="79" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 11px; fill: #1E293B">
          Split nodes &amp; branches
        </text>
        <text x="264" y="93" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; fill: #475569">
          Route units left/right by cutpoints
        </text>

        <!-- 3. Terminal Leaf Nodes -->
        <line x1="258" y1="146" x2="230" y2="118" stroke="#D97706" stroke-width="1.6" stroke-dasharray="3.5,2.5" marker-end="url(#ta-arr-amber)" />
        <line x1="258" y1="156" x2="142" y2="181" stroke="#D97706" stroke-width="1.6" stroke-dasharray="3.5,2.5" marker-end="url(#ta-arr-amber)" />
        <text x="264" y="150" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 11px; fill: #B45309">
          Terminal leaf nodes ("leaves")
        </text>
        <text x="264" y="164" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; fill: #475569">
          No further splits; assign scalar
        </text>
        <text x="264" y="177" style="font-family: Avenir Next, Inter, sans-serif; font-size: 10px; fill: #475569">
          predictions (a₁, a₂, a₃)
        </text>
      </svg>
    </div>

    <!-- Right: Equivalent Step-Function Partition of Covariate Space -->
    <div class="col-span-5 card-panel p-3.5 space-y-2 border-t-4 border-t-sky-600 bg-sky-50/25">
      <div class="text-xs font-bold uppercase tracking-wider text-sky-700">
        2. Equivalent Partition of Covariate Space
      </div>

      <svg viewBox="0 0 260 158" class="w-full h-auto">
        <g transform="translate(64, 10)">
          <!-- Regions -->
          <rect x="0" y="0" width="46" height="60" fill="#FFFBEB" />
          <rect x="0" y="60" width="46" height="60" fill="#FEF3C7" opacity="0.55" />
          <rect x="46" y="0" width="114" height="120" fill="#F0F9FF" />

          <!-- Outer box & split lines -->
          <rect x="0" y="0" width="160" height="120" fill="none" stroke="#0F2942" stroke-width="2.2" />
          <line x1="46" y1="0" x2="46" y2="120" stroke="#0F2942" stroke-width="2" />
          <line x1="0" y1="60" x2="46" y2="60" stroke="#0F2942" stroke-width="2" />

          <!-- Labels -->
          <text x="23" y="30" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 14px; fill: #92400E">&mu;₂</text>
          <text x="23" y="90" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 14px; fill: #92400E">&mu;₁</text>
          <text x="103" y="60" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 14.5px; fill: #0369A1">&mu;₃</text>

          <!-- Ticks & Axis titles -->
          <text x="-7" y="60" text-anchor="end" dominant-baseline="central" style="font-family: Menlo, monospace; font-size: 10px; fill: #475569">0.5</text>
          <text x="-36" y="60" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12.5px; fill: #0F2942">X₂</text>
          <text x="46" y="133" text-anchor="middle" style="font-family: Menlo, monospace; font-size: 10px; fill: #475569">0.3</text>
          <text x="80" y="146" text-anchor="middle" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12.5px; fill: #0F2942">X₁</text>
        </g>
      </svg>

      <div class="text-[0.74rem] text-slate-700 leading-snug">
        Tree structure <b><i>T</i></b> divides covariates into disjoint rectangular regions <i>A</i><sub>1</sub>, &hellip;, <i>A<sub>L</sub></i>, and leaf vector <b><i>M</i></b> = (&mu;<sub>1</sub>, &hellip;, &mu;<sub><i>L</i></sub>) assigns a constant step height to each region:
        <div class="bg-white border border-sky-200 rounded px-2 py-0.5 mt-1.5 text-center text-[0.78rem] text-slate-900">
          <slot />
        </div>
      </div>
    </div>
  </div>
</template>
