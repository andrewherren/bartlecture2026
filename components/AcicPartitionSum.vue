<template>
  <div class="space-y-2.5 mt-1 select-none">
    <!-- Top Row: Two Depth-2 Trees (LHS) + Prior Complexity Penalization Bullets (RHS) -->
    <div class="grid grid-cols-12 gap-3.5 items-center">
      <div class="col-span-7 card-panel px-3 py-2">
        <svg viewBox="0 0 430 132" class="w-full h-auto overflow-visible">
          <!-- TREE 1: X1 <= 0.3 -> left X2 <= 0.5 (a1, a2), right a3 -->
          <g transform="translate(10, 4)">
            <line x1="88" y1="22" x2="48" y2="54" stroke="#334155" stroke-width="1.9" stroke-linecap="round" />
            <line x1="104" y1="22" x2="144" y2="54" stroke="#334155" stroke-width="1.9" stroke-linecap="round" />
            <rect x="62" y="6" width="68" height="22" rx="5" fill="#F1F5F9" stroke="#64748B" stroke-width="1.4" />
            <text x="96" y="17.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 11px; fill: #0F2942">
              X₁ ≤ 0.3
            </text>

            <!-- Left internal split X2 <= 0.5 -->
            <line x1="40" y1="70" x2="18" y2="100" stroke="#334155" stroke-width="1.9" stroke-linecap="round" />
            <line x1="56" y1="70" x2="78" y2="100" stroke="#334155" stroke-width="1.9" stroke-linecap="round" />
            <rect x="14" y="52" width="68" height="22" rx="5" fill="#F1F5F9" stroke="#64748B" stroke-width="1.4" />
            <text x="48" y="63.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 11px; fill: #0F2942">
              X₂ ≤ 0.5
            </text>

            <!-- Leaves a1, a2, a3 -->
            <g transform="translate(16, 111)">
              <circle r="13.5" fill="#FFFFFF" stroke="#0F2942" stroke-width="1.7" />
              <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12px; fill: #0F2942">a₁</text>
            </g>
            <g transform="translate(80, 111)">
              <circle r="13.5" fill="#FFFFFF" stroke="#0F2942" stroke-width="1.7" />
              <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12px; fill: #0F2942">a₂</text>
            </g>
            <g transform="translate(148, 63)">
              <circle r="14" fill="#E0F2FE" stroke="#0284C7" stroke-width="1.9" />
              <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 12px; fill: #0369A1">a₃</text>
            </g>
          </g>

          <!-- Plus Sign -->
          <text x="208" y="68" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 20px; fill: #475569">+</text>

          <!-- TREE 2: X2 <= 0.75 -> left X1 <= 0.7 (b1, b2), right b3 -->
          <g transform="translate(236, 4)">
            <line x1="90" y1="22" x2="50" y2="54" stroke="#334155" stroke-width="1.9" stroke-linecap="round" />
            <line x1="106" y1="22" x2="146" y2="54" stroke="#334155" stroke-width="1.9" stroke-linecap="round" />
            <rect x="61" y="6" width="74" height="22" rx="5" fill="#F1F5F9" stroke="#64748B" stroke-width="1.4" />
            <text x="98" y="17.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 11px; fill: #0F2942">
              X₂ ≤ 0.75
            </text>

            <!-- Left internal split X1 <= 0.7 -->
            <line x1="42" y1="70" x2="20" y2="100" stroke="#334155" stroke-width="1.9" stroke-linecap="round" />
            <line x1="58" y1="70" x2="80" y2="100" stroke="#334155" stroke-width="1.9" stroke-linecap="round" />
            <rect x="16" y="52" width="68" height="22" rx="5" fill="#F1F5F9" stroke="#64748B" stroke-width="1.4" />
            <text x="50" y="63.5" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 11px; fill: #0F2942">
              X₁ ≤ 0.7
            </text>

            <!-- Leaves b1, b2, b3 -->
            <g transform="translate(18, 111)">
              <circle r="13.5" fill="#FFFFFF" stroke="#0F2942" stroke-width="1.7" />
              <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12px; fill: #0F2942">b₁</text>
            </g>
            <g transform="translate(82, 111)">
              <circle r="13.5" fill="#FFFFFF" stroke="#0F2942" stroke-width="1.7" />
              <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12px; fill: #0F2942">b₂</text>
            </g>
            <g transform="translate(150, 63)">
              <circle r="14" fill="#FEF3C7" stroke="#D97706" stroke-width="1.9" />
              <text text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 12px; fill: #92400E">b₃</text>
            </g>
          </g>
        </svg>
      </div>

      <div class="col-span-5 card-panel p-3.5 text-[0.75rem] text-slate-700 space-y-1.5 border-t-4 border-t-sky-600 bg-sky-50/25">
        <div class="text-[0.69rem] font-bold uppercase tracking-wider text-sky-700">
          How the Prior Penalizes Complexity
        </div>
        <ul class="list-disc pl-4 space-y-1 leading-snug">
          <li><b>Small trees:</b> Simple basis functions with very few jumps per tree.</li>
          <li><b>Shrunk leaf values:</b> End-node jumps are pulled toward zero.</li>
          <li><b>Smooth ensemble surface:</b> Adjacent cells share most parameters!</li>
        </ul>
      </div>
    </div>

    <!-- Bottom Row: [Partition 1] + [Partition 2] = [Refined 6-Cell Partition] + Shared-Parameter Callout -->
    <div class="card-panel px-4 py-2.5">
      <svg viewBox="0 0 760 154" class="w-full h-auto overflow-visible">
        <defs>
          <marker id="acic-arr" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
            <path d="M 0 1.5 L 8.5 5 L 0 8.5 z" fill="#0369A1" />
          </marker>
        </defs>

        <!-- PARTITION 1 (x: 44..164, y: 12..124; w=120, h=112) -->
        <g transform="translate(44, 12)">
          <!-- Right region a3 (x > 0.3 => 36..120) -->
          <rect x="36" y="0" width="84" height="112" fill="#F0F9FF" />
          <rect x="0" y="0" width="120" height="112" fill="none" stroke="#0F2942" stroke-width="2.2" />
          <!-- X1 = 0.3 vertical line (x = 36) -->
          <line x1="36" y1="0" x2="36" y2="112" stroke="#0F2942" stroke-width="1.8" />
          <!-- X2 = 0.5 horizontal line on left (y = 56) -->
          <line x1="0" y1="56" x2="36" y2="56" stroke="#0F2942" stroke-width="1.8" />

          <text x="18" y="28" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 13px; fill: #0F2942">a₂</text>
          <text x="18" y="84" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 13px; fill: #0F2942">a₁</text>
          <text x="78" y="56" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 13.5px; fill: #0369A1">a₃</text>

          <!-- Ticks & Axis Labels -->
          <text x="-6" y="56" text-anchor="end" dominant-baseline="central" style="font-family: Menlo, monospace; font-size: 9.5px; fill: #475569">0.5</text>
          <text x="-34" y="56" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12px; fill: #0F2942">X₂</text>
          <text x="36" y="124" text-anchor="middle" style="font-family: Menlo, monospace; font-size: 9.5px; fill: #475569">0.3</text>
          <text x="60" y="139" text-anchor="middle" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12px; fill: #0F2942">X₁</text>
        </g>

        <!-- Plus Sign -->
        <text x="192" y="68" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 20px; fill: #475569">+</text>

        <!-- PARTITION 2 (x: 226..346, y: 12..124; w=120, h=112) -->
        <g transform="translate(226, 12)">
          <!-- Top region b3 (X2 > 0.75 => y = 0..28) -->
          <rect x="0" y="0" width="120" height="28" fill="#FFFBEB" />
          <rect x="0" y="0" width="120" height="112" fill="none" stroke="#0F2942" stroke-width="2.2" />
          <!-- X2 = 0.75 horizontal line (y = 28) -->
          <line x1="0" y1="28" x2="120" y2="28" stroke="#0F2942" stroke-width="1.8" />
          <!-- X1 = 0.7 vertical line on bottom (x = 84, y = 28..112) -->
          <line x1="84" y1="28" x2="84" y2="112" stroke="#0F2942" stroke-width="1.8" />

          <text x="60" y="14" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 13px; fill: #92400E">b₃</text>
          <text x="42" y="70" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 13px; fill: #0F2942">b₁</text>
          <text x="102" y="70" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 13px; fill: #0F2942">b₂</text>

          <text x="-5" y="28" text-anchor="end" dominant-baseline="central" style="font-family: Menlo, monospace; font-size: 9.5px; fill: #475569">0.75</text>
          <text x="84" y="124" text-anchor="middle" style="font-family: Menlo, monospace; font-size: 9.5px; fill: #475569">0.7</text>
          <text x="60" y="139" text-anchor="middle" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12px; fill: #0F2942">X₁</text>
        </g>

        <!-- Equals Sign -->
        <text x="371" y="68" text-anchor="middle" dominant-baseline="central" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 20px; fill: #475569">=</text>

        <!-- COMBINED 6-CELL PARTITION (x: 412..552, y: 12..124; w=140, h=112) -->
        <!-- X1 = 0.3 -> x=42; X1 = 0.7 -> x=98; X2 = 0.75 -> y=28; X2 = 0.5 -> y=56 -->
        <g transform="translate(412, 12)">
          <!-- Highlighted right cells sharing a3 -->
          <rect x="42" y="0" width="98" height="112" fill="#E0F2FE" opacity="0.7" />
          <rect x="0" y="0" width="140" height="112" fill="none" stroke="#0F2942" stroke-width="2.2" />

          <!-- Lines from Tree 1 & Tree 2 -->
          <line x1="42" y1="0" x2="42" y2="112" stroke="#0F2942" stroke-width="1.8" />
          <line x1="0" y1="56" x2="42" y2="56" stroke="#0F2942" stroke-width="1.8" />
          <line x1="0" y1="28" x2="140" y2="28" stroke="#0F2942" stroke-width="1.8" />
          <line x1="98" y1="28" x2="98" y2="112" stroke="#0F2942" stroke-width="1.8" />

          <!-- 6 Cell Labels -->
          <text x="21" y="14" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 11px; fill: #0F2942">a₂+b₃</text>
          <text x="21" y="42" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 11px; fill: #0F2942">a₂+b₁</text>
          <text x="21" y="84" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 11px; fill: #0F2942">a₁+b₁</text>

          <text x="91" y="14" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 11.5px; fill: #0369A1">a₃ + b₃</text>
          <text x="70" y="70" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 11.5px; fill: #0369A1">a₃+b₁</text>
          <text x="119" y="70" text-anchor="middle" dominant-baseline="central" style="font-family: Georgia, Charter, serif; font-style: italic; font-weight: 700; font-size: 11.5px; fill: #0369A1">a₃+b₂</text>

          <text x="-5" y="28" text-anchor="end" dominant-baseline="central" style="font-family: Menlo, monospace; font-size: 9px; fill: #475569">0.75</text>
          <text x="-5" y="56" text-anchor="end" dominant-baseline="central" style="font-family: Menlo, monospace; font-size: 9px; fill: #475569">0.5</text>
          <text x="42" y="124" text-anchor="middle" style="font-family: Menlo, monospace; font-size: 9.5px; fill: #475569">0.3</text>
          <text x="98" y="124" text-anchor="middle" style="font-family: Menlo, monospace; font-size: 9.5px; fill: #475569">0.7</text>
          <text x="70" y="139" text-anchor="middle" style="font-family: Georgia, Charter, serif; font-style: italic; font-size: 12px; fill: #0F2942">X₁</text>
        </g>

        <!-- Arrows from Shared-Parameter Callout into adjacent cells a3+b3 and a3+b2 -->
        <line x1="594" y1="50" x2="536" y2="27" stroke="#0369A1" stroke-width="1.9" marker-end="url(#acic-arr)" />
        <line x1="594" y1="60" x2="546" y2="49" stroke="#0369A1" stroke-width="1.9" marker-end="url(#acic-arr)" />

        <!-- Callout Box on Far Right -->
        <rect x="598" y="18" width="156" height="88" rx="7" fill="#F0F9FF" stroke="#0284C7" stroke-width="1.5" />
        <text x="676" y="37" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 10.2px; fill: #0369A1">
          Small trees = many
        </text>
        <text x="676" y="51" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-weight: 700; font-size: 10.2px; fill: #0369A1">
          shared parameters
        </text>
        <text x="676" y="69" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.8px; fill: #1E293B">
          Adjacent regions share
        </text>
        <text x="676" y="83" text-anchor="middle" style="font-family: Avenir Next, Inter, sans-serif; font-size: 9.8px; fill: #1E293B">
          leaf <tspan style="font-family: Georgia, serif; font-style: italic; font-weight: 700">a₃</tspan> &rarr; similar predictions!
        </text>
      </svg>
    </div>
  </div>
</template>
