# Caller mode of `/review-story auto`

A calling skill, such as `deliver`, runs `/review-story <story> auto [X]` through the Skill tool and hands over four
inputs in its prompt. Each replaces an up-front question of "Auto mode" and the step behind it:

1. **Branch ruling**: replaces the branch check of step 5 and the branch question. The caller has settled that the
   loop's commits go on the current branch.
2. **Reviewer model**: replaces the model question and the choice in "Reviewer independence". The caller has already
   picked one other than the story's author's and the orchestrator's; every round is dispatched to it, and `By` in the
   journal names it.
3. **Dirty-documents decision**, `commit` or `decline`: replaces step 0's clean-commit offer and the uncommitted story
   documents question. With `commit`, step 0 makes `Commit story <n> documents before review (#<n>)` whenever the story
   documents are uncommitted, without asking; with `decline`, the loop doesn't start, as when the user declines.
4. **Baseline check result** (`green`, `missing`, `skeleton, nothing checked`, or a red one the user chose to run past):
   replaces running `scripts/check` up front and the red-baseline question. A red one means the loop runs without check
   gating, and the address passes don't revert a finding for a failure it already showed. The loop's own check (loop
   step 7) still runs.

With all four given and valid arguments (a story that resolves to exactly one `.stories/` directory, a valid X, no
`nocommit`), nothing is asked before round 1. Caller mode exists only inside `auto`.
