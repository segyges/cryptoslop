# Working on a v2 proposition

Follow the numbered DAG and dependency rules in [the v1 roadmap, §§2–3](../formalization/ROADMAP.md). Use these conventions for new propositions.

1. Before writing a proof, state the proposition, list its premises, and assign each premise to a leaf. Number top-level modules in dependency order. A derivation root imports its own leaves. Leaves import only earlier numbered project modules and never their own parent or siblings. Move a shared prerequisite into an earlier module. Import the specific earlier leaf when importing its root would introduce heuristic dependencies.
2. Keep shared definitions in the axiom-free prelude. Put cited literature declarations in proof-free `*_Axioms` modules and name them `AXIOM_*`. Put any explicitly retained mathematical conjecture in a separate proof-free `*_Heuristics` module as `HEURISTIC_*`. Derivation leaves contain proofs without new axioms or placeholders. Keep the verification entry point at the tip of the DAG.
3. Write the entire Lean for the proposition, including all new leaves, the root statement and proof, and the verification entry, **before invoking Lean**. If work is delegated, give each worker explicit leaf paths; only the coordinator invokes Lean.
4. Once the complete proposition is on disk, check it and inspect its public statement and `#print axioms` output. Collect diagnostics, make a coherent correction, and recheck the affected target. Run the integrated build when the target is ready. Avoid per-lemma builds, polling builds, and concurrent checks of the same workspace.
5. Record what the check established. If a premise fails, preserve the counterexample or narrow the result. A cost cap assumed in a parameter, structure field, or typeclass still counts as an assumption.
