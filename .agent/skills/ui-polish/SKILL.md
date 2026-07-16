---
name: ui-polish
description: Review and polish newly built React/Vue/TypeScript UI components to the Impeccable (performance / zero-CLS) and Emil Kowalski (interaction / spring motion) standards. Use after a component's base logic and data flow are complete, before marking any UI task done. Orchestrates the impeccable, emil-design-eng, and find-animation-opportunities skills.
---

# ui-polish

Final quality gate for frontend components. Run the gates in order. Do NOT declare a
component done until every gate passes. If a gate fails, block completion and report
what remains.

This skill is a thin orchestrator — it invokes existing installed skills rather than
re-deriving their guidance:
- `impeccable` — performance / visual polish
- `emil-design-eng` — interaction design philosophy (Emil Kowalski)
- `find-animation-opportunities` — decide what SHOULD move (and reject what shouldn't)

## Gate 1 — CLS audit (The Impeccable Standard)

Invoke the `impeccable` skill on the component, then verify:
- Every `<img>` / media / embed has explicit `width` + `height` (or aspect-ratio box).
- Below-the-fold media is lazy-loaded (`loading="lazy"` or intersection-based).
- Skeletons / placeholders reserve the FINAL rendered dimensions — no reflow when
  data arrives.
- No layout shift on async data render, font swap, or late-mounted content.

Target: **Zero Cumulative Layout Shift.**

## Gate 2 — Animation audit (The Emil Kowalski Standard)

1. Invoke `find-animation-opportunities` FIRST. Decide what genuinely benefits from
   motion. **No premature animation** — reject decorative motion that adds no signal.
2. Invoke `emil-design-eng` for interaction guidance on the elements that should move.
3. Replace every raw CSS transition on interactive components (Modal, Tooltip, CTA,
   Popover, Sheet) — especially `transition: all 0.3s ease` — with Framer Motion
   spring physics:

   ```tsx
   <motion.div
     transition={{ type: "spring", stiffness: 400, damping: 30 }}
   >
   ```

   Keep raw CSS only for trivial non-interactive hover/color changes where a spring
   adds nothing.
4. Verify motion runs at 60/120fps without jank — animate transform/opacity (GPU
   compositable), not layout properties (width/height/top/left). Check for dropped
   frames on mount/unmount and gesture transitions.

## Gate 3 — Report

State clearly:
- CLS fixes applied (which elements got explicit dimensions / lazy-loading).
- Motion decisions: what now animates, what was intentionally left static, and why.
- Which springs replaced which CSS transitions.
- Performance: confirmed 60/120fps, no jank; any properties moved off the layout path.
- Gate verdicts: PASS / FAIL per gate. On any FAIL, list the remaining work and do
  NOT mark the task done.
