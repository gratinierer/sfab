# Gate table

Every wait point a `/deliver` run meets, with its `gate=` token for `gate answered` and HALT lines (see
[ledger.md](ledger.md)). This is the one place the row→token mapping lives. `Rows` are the gate inventory's stable IDs, kept so
rows can be cross-referenced. A token may name a class of rows; `check-red` covers every red check, at a phase entry or mid-run.

The `Auto` column is the closed substitution table of an `auto` run: it substitutes exactly what that column says and
nothing else. Every substitution writes its `gate answered (gate=<token>, by=auto; <answer>)` line right after it is
made, the note naming the substitute ("auto table: …"), A cell
reading "halt" halts with that token. A wait point a driven skill raises that no row lists halts with `uncovered-gate`;
the run never guesses an answer.

Wait points the run makes unreachable are not gates: the branch ruling and the integration-branch question (the run
owns the story branch), the story question of every driven skill (the run passes the story), the push and PR offers
(never in a run), `start-story`'s and `to-spec`'s setup pointers (phase 0 runs first), and `to-tickets`' missing-spec
stop (the `to-spec` completion fact precedes it).

**Supervised** is what a supervised run does at the wait point. "Live" means the driven skill asks the user as it
always does, and the run appends `gate answered (gate=<token>, by=user; <answer>)` right after the answer. **Auto** is
what an `auto` run does there; "as supervised" means the mode changes nothing.

## Answered gates

| Wait point | Rows | Token | Supervised | Auto |
|---|---|---|---|---|
| Frame corrections, grill round and confirmation | B3, C1–C4, C6 | `frame` | live; one line per `start-story` phase, when the frame is settled | draft, then self-correct in at most three rounds, then one self-grill round, each answer recorded under `story.md`'s `## Clarifications` marked `by=auto`; points still unresolved go on the frame's Uncertainties line. This record meets `frame`'s Done-when confirmation. One line per `start-story` phase, not one per answer. Epic scope still halts |
| GitHub issue creation for a freeform idea | A1 | `issue-create` | not asked: created per `docs/agents/commit-policy.md`, as [SKILL.md](SKILL.md)'s `start-story` phase says; `by=auto`, the note the new number | as supervised |
| Cross-repo issue confirmation | B1 | `cross-repo-issue` | live | proceed when the issue is exactly the `/deliver` argument; halt when it was inferred |
| Folder slug confirmation | B2 | `slug` | live | derive the slug from the issue title and proceed; halt when another `.stories/<n>-*/` folder would collide |
| Prototype verdict, one per `prototype` ticket | D1, D2 | `prototype-verdict` | live, through `decision-form`; the note leads with the ticket ([ledger.md](ledger.md)) | settled `by=auto` where [de-risk](../de-risk/SKILL.md) allows it, one line per ticket; otherwise halt, the ticket and the ambiguity as the blocker |
| Prototype shape, logic or UI | D3 | `prototype-shape` | live | self-pick by `prototype`'s fallback (the branch that better matches the surrounding code), stating the assumption at the top of the prototype; the note leads with the ticket ([ledger.md](ledger.md)) |
| Seam sketch | E2 | `seams` | live | self-approved after one check of the seams against the spec. Only `to-spec`'s sketch: seams inside `implement-story` stay with its issue files |
| Breakdown quiz | F1 | `breakdown` | live, until the user approves; the note lists the approved tickets' numbers (`05, 06, 07, 08, 09`), which `to-tickets`' completion fact ([ledger.md](ledger.md)) checks | self-approved after one self-critique pass against `to-tickets`' vertical-slice rules; the note as supervised |
| Uncommitted story documents | G4, H6, I6, J7, J8 | `dirty-story-docs` | asked once per story, the first time a phase boundary finds them dirty; "commit" is recorded and applies to every later phase. A decline is no `gate answered` line: the run halts with this token, so the resume asks again | "commit", once per story, at the first dirty boundary; applies to every later phase |
| Finding decisions in an interactive `address-*` walk | H2, H3, K2 | `finding` | live, one line per finding, its note leading with the `R<n>`/`C<n>` ([ledger.md](ledger.md)) and giving the outcome | no walk: the loops' own `address-* auto` passes decide what `auto` may, in `review.md`/`code-review.md`, recorded as `by=auto` lines per [SKILL.md](SKILL.md) "Leftover rows"; waivers and judgement holds stay `open`, never substituted, and the rows a loop leaves `open` halt with `review-loop-exhausted` |
| Story move to `.stories/done/` | I14, K4 | `story-move` | asked by the close phase; a "no" is no `gate answered` line: the run halts with this token, so the resume asks again | answered yes |
| GitHub issue close at close | I15, K3 | `issue-close` | always asked, once, by the close phase, `by=user`, written before the story moves ("never close it without asking", `docs/agents/github.md`) | as supervised: the one ask that survives `auto` |

## Supplied by the run

| Wait point | Rows | Token | Supervised | Auto |
|---|---|---|---|---|
| Reviewer model, and the same-model go-ahead | G3, G6, I5, J6 | — | the start block settles it into a `reviewer model settled` line; every review loop gets it in caller mode, so the go-ahead is never offered | as supervised: the start block asks, when it must, before the run goes unattended |
| Code author model | J5 | `author-model` | not asked: derived from the orchestrator's model and the `Co-Authored-By` trailers of every ticket commit of the story (the body line [implement-story](../implement-story/SKILL.md)'s "Review base" defines), searched over the story branch's whole history rather than from a run-log sha, for the start block's reviewer-model step. A trailer naming only a vendor (`Claude`) counts as every model of that vendor | as supervised; no line |
| Story-review start gate of `implement-story` | I4 | `impl-start-gate` | guaranteed before `implement-story` (see its phase); if it would still fire, the run re-enters `review-story` | as supervised |
| `implement-story` step 10's story-move and issue-close offers | I14, I15 | — | answered "defer to close" by the run, without asking; no line | as supervised |

## Halts

Each stops the run with `HALT: gate=<token>, blocker=…; resume: …` at the phase boundary (see "Halts" in
[SKILL.md](SKILL.md)), in both modes unless the row names one mode. No mode answers them.

| Wait point | Rows | Token |
|---|---|---|
| Epic-sized idea or frame | B4, C5 | `epic-scope` |
| GitHub issue creation failed | A1 | `issue-create-failed` |
| `gh` not logged in | A4 | `gh-auth` |
| A prototype verdict left open: by the user, or ambiguous in `auto` | D1 | `prototype-verdict` |
| Standards files fail `review-code` step 3a mid-run | I1, J3 | `standards-gate` |
| Red check: a phase-entry baseline, a second implementer failure, the close gate's failing check, an address pass failing beyond the baseline | G7, I2, I10, I13, J4, J8, J10, H5 | `check-red` |
| Unclear seam stopping an issue | I9 | `unclear-seam` |
| A recorded breakdown published only in part | F1 | `tickets-partial` |
| A story under `.stories/done/` failing an earlier phase's completion fact | — | `moved-story-invalid` |
| Rows still open after the walkthrough and its review loop | G9, G10, J10, K1 | `review-loop-exhausted` |
| No model distinct from the orchestrator and the implementers | G3, G6, I5 | `reviewer-model-missing` |
| Issues the run can't close (not `ready-for-agent`, or blocked by another story) | — | `issues-open` |
| Story move declined (supervised) | I14 | `story-move` |
| Story documents commit declined (supervised) | G4 | `dirty-story-docs` |
| Cross-repo issue inferred, not given as the argument (`auto`) | B1 | `cross-repo-issue` |
| Derived slug collides with another story folder (`auto`) | B2 | `slug` |
| A wait point no row of this file lists (`auto`) | — | `uncovered-gate` |
