# Agent Operating Rules (`classiquant`)

1. **Zero Web Search:** Wave 0 is permanently closed. Never call `search_web` or access external network resources.
2. **Zero External Proof Reading & Sibling Isolation:**
   - Never read, inspect, or grep anything inside `../pnp` (or any path outside `.`).
   - Never attempt to reconstruct, search for, or read external proofs of black-box theorems in `AXIOMS.md` (especially `G1`, `L1`–`L4`, `N1`–`N3`, `D1`, `P1`–`P3`). Use them strictly via their stated black-box interfaces.
3. **Zero Lean & Zero Scripts (Pure Text Mathematics Only):** Do not write or invoke Lean, Python, or any shell/verification scripts (`run_command` is prohibited for research branches). Conduct all derivations, sanity checks, and small-case algebraic verifications purely by hand in text. You may use as much text scratch space as needed (e.g., `<branch-dir>/SCRATCH.md`), as long as your final `<branch-dir>/OUTPUT.md` stays within the reasonable size budget below.
4. **Branch Isolation:** Write all files for your assigned branch strictly inside `./<branch-dir>/`. Do **not** edit `AXIOMS.md`, `SYNTHESIS.md`, or `TECHNICAL-REPORT.md` (the coordinator maintains those).
5. **`OUTPUT.md` Format & Budget (~10,000–14,000 characters):**
   Every branch must conclude by writing `<branch-dir>/OUTPUT.md` with:
   - **Executive Verdict:** (`PROVED`, `CONDITIONAL / PARTIAL`, `SHARPENED REDUCTION`, or `KILL / OBSTRUCTION`) + 3–5 bullet summary.
   - **1. Main Findings, Theorems & Self-Contained Proofs:** Precise definitions, quantifiers, promise conditions, and complete proofs (distinguishing `[Proved]`, `[Conditional on X]`, and `[Open Conjecture]`).
   - **2. Exact Axiom Usage & Needed Assumptions:** Explicitly separate standard theorems from `AXIOMS.md` vs. any unproved conjecture (e.g., `PACC + PGC`, `NP != coNP`, derandomization `E not in SIZE(2^(eps n))`).
   - **3. Exact Bottleneck / Surviving Frontier:** Pinpoint the exact mathematical wall or surviving constructive route.
   - **4. Red-Team Self-Check:** Check relativization (`Raz-Tal`), promise-gap legality (no illegal threshold queries inside `PromiseBQP` forbidden bands), syntactic vs. semantic `BQP`, and `PH`-collapse traps.
   - **5. External Theorems Cited:** List any classic published theorem used beyond `AXIOMS.md` so the coordinator can verify and add it.
   - **6. Recommended Next Dispatches:** 2–3 concrete, falsifiable next hypotheses to chase.

6. **30-Minute Wave Time Cap:** Every wave is capped at 30 minutes (`schedule` timer at `1800s`). Aim to complete all analysis and `<branch-dir>/OUTPUT.md` within ~20–25 minutes; if you receive a 30-minute wrap-up nudge from the coordinator, immediately stop new exploration and write out your wrap-up `OUTPUT.md` with whatever theorems are rigorously established so far.
