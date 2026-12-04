---
name: deliver
description: Deliver one story from idea to closed story on its story branch, driving every phase skill in order.
disable-model-invocation: true
---

# Deliver

Carry one story from an idea, a GitHub issue number or an existing story folder to a closed story on its story branch. Each
phase is the existing skill, invoked inline with the Skill tool in this conversation; this skill only sequences
them, records the run in the story's ledger, and resumes where an earlier run stopped. A `/deliver` run counts as
the user's explicit invocation of every phase skill it drives ("Delivering work" in `AGENTS.md`): it legalizes
invocation only and answers no gate.

The run never pushes, opens a pull request or deploys. It creates the story's GitHub issue without asking, as
`docs/agents/commit-policy.md` allows, and asks before closing it ([gates.md](gates.md)).

References, read when the step names them:

- [ledger.md](ledger.md): the `delivery.md` ledger — line grammar, state, resumption, derivation, commit shape;
- [gates.md](gates.md): every wait point with its `gate=` token and what the run does there.

## Arguments

`/deliver [idea | n | story-dir] [auto]`

- **idea**: freeform text, usually quoted. Starts a new story.
- **n**: a GitHub issue number (`42` or `#42`). An existing `.stories/<n>-*/` (or `.stories/done/<n>-*/`) is that
  story; otherwise a new story is scaffolded from the issue.
- **story-dir**: a `.stories/` directory name or path, resolving to exactly one story.
- **bare** `/deliver`: infer the story from the current branch, by the `<n>-` prefix it carries; ask when none or several
  `.stories/` directories match.
- **`auto`** is a keyword, never a story: it selects **auto** mode (see "Auto mode").
- There is no `nocommit`: the run's commits follow the commit policy unconditionally, and typing `/deliver` is the
  ask for them (never for a push).

Without `auto` the run is **supervised**: every gate the driven skills ask stays live, as in [gates.md](gates.md).

## Auto mode

An `auto` run is unattended after its start block. At each wait point it does what the `Auto` column of
[gates.md](gates.md) says. Its issue-close ask still asks ([gates.md](gates.md)).

## Start block

Everything here runs before the run's first write.

1. **Resolve the argument** as above. A terminal story ("State" in [ledger.md](ledger.md)) is reported from its
   ledger and the story folder, and nothing is written, once every earlier phase's completion fact holds (read-only,
   as step 6 validates them); a failing one halts with `moved-story-invalid`, its blocker as
   [ledger.md](ledger.md#derivation) describes: print the `HALT:` line of ["Halts"](#halts) in chat instead of
   appending it, since a terminal story's ledger takes no writes. Any other story goes on through steps 2 to 5, and step 6
   picks its phase. A `close` that step 6 derives (a story already under `.stories/done/`, an interrupted close) is committed alone
   as `Delivery: close done (#<n>)`.
2. **Phase 0, readiness.** Check all of these and report every failure together, each with its pointer; on any
   failure stop and write nothing:
   - the tracker is set up: `docs/agents/issue-tracker.md` (with "Starting work from a bare GitHub issue", "Before
     implementing a story" and "Closing an issue or story"), `docs/agents/triage-labels.md` and
     `docs/agents/github.md` with a repo → otherwise name the missing file;
   - `CODING_STANDARDS.md` and `SECURITY_RULES.md` are filled and dated: each passes `review-code` step 3a's checks
     1–4 with no stop, the placeholder allowance included (a placeholder fails here) → the 3a message; keep 3a's
     warnings for the report;
   - `scripts/check` exists → otherwise name it as missing; a skeleton passes with a warning kept for the report;
   - `gh` works for the repo: `gh auth status` succeeds (otherwise `gh-auth`: ask the user to run `! gh auth login`,
     never run it) and `gh issue list --limit 1` succeeds; show each of these read-only commands before running it.
3. **Branch** (existing story only): the current branch must carry the story's `<n>-` prefix. If not, and the tree is clean and
   exactly one local branch carries it, switch to it and say so; otherwise stop, ask the user to check it out, and
   write nothing.
4. **Reviewer model.** Read the newest `reviewer model settled` line of the story's ledger, if any. Ask the user for
   a reviewer model, naming the orchestrator's model and the available ones, when there is no such line, or its model
   is no longer available, or it is now the orchestrator's or an implementer's model (implementers run on the
   orchestrator's model unless the run names another; earlier runs' implementers per the `author-model` row of
   [gates.md](gates.md)). The answer must differ from both. With none distinct, halt
   with `reviewer-model-missing` (see "Halts"). A new answer becomes a new `reviewer model settled` line; a resumed run
   with a valid line asks nothing. Under `/deliver` the same-model go-ahead of `review-story` and `review-code` is never
   offered, in either mode.
5. **Run started.** For an existing story, create the ledger if missing and append `run started (<mode>[, resume][,
   arg "<argument>"]) at <sha>`, `<mode>` being `supervised` or `auto`, then the `reviewer model settled` line if
   step 4 produced one; commit the ledger alone as `Start delivery run (#<n>)`. For a new story there is no folder
   yet: keep these lines and their stamps, and write them first, in this order, when the `start-story` phase creates
   the folder.
6. **Find the phase to run**: the first phase whose last ledger line is not a `done`, after validating the brackets
   against their completion facts (all of them; for a moved story, see the completion facts in [ledger.md](ledger.md#derivation)) and appending `derived:` or `re-entered` lines per "Derivation" in
   [ledger.md](ledger.md); validating `review-story` or `implement-story` also records their decided rows per
   ["Leftover rows"](#leftover-rows). A new story starts at `start-story`.

Done when the run started line is written (or held, for a new story), every row that ["Leftover rows"](#leftover-rows)
makes eligible in a validated `review-story` or `implement-story` record has its `finding` line, and the next phase is known.

## Phases

Run the phases in this order, from the one step 6 found. Each phase: append `phase <name> started` (with
`re-entered; artifact: <fact>` on re-entry), run it, check its completion fact, append `phase <name> done (<what
landed>)`, commit the story documents the phase left uncommitted (see "Story documents"), then commit the ledger
alone as `Delivery: <phase> done (#<n>)`. A driven skill's run-level stop and its one-line `Next:` statement close the
phase: the statement is the arrow to the next phase, not a question. Its gates keep full force: they ask and wait, and
each answer gets its `gate answered` line ([gates.md](gates.md)). In an `auto` run each is answered or halted per
"Auto mode" instead. A wait point the ledger already answered gets the recorded answer instead of the ask, in either
mode.

### 1. `start-story`

Invoke `start-story` with the idea or the issue number, stating in the prompt that `deliver` is the caller. Its flow
frames the story (frame corrections, grill round), creates the GitHub issue for a freeform idea, confirms the slug and
scaffolds.

- **Issue creation**, in both modes: once the frame is settled, create the issue without asking, per
  `docs/agents/commit-policy.md`'s "Whenever a new GitHub issue is created", and hold
  `gate answered (gate=issue-create, by=auto; #<n>)` for the ledger. A failure halts with `issue-create-failed`.

- **Story branch**: once the key and slug are settled, before the folder is created, stay on the current branch if
  it carries the `<n>-` prefix; else switch to an existing `<n>-…` branch; else create one from `HEAD` in the current
  checkout with `gh issue develop <n> --name <n>-<slug> --checkout`. Announce it; the `phase start-story done` line names it. Worktrees stay the user's.
- **Ledger**: when the folder exists, create `delivery.md` with the held start-block lines, `phase start-story
  started` and the held `issue-create` line.
- **Epic scope**: when `start-story` gives its split notice, or the frame is plainly not one story, halt with
  `epic-scope`; never pick the smaller story. **Issue creation failure** halts with `issue-create-failed`.
- Write one `gate answered (gate=frame, by=user|auto; …)` line when the frame is settled, and a line for each slug and
  cross-repo answer. In `auto`, `start-story`'s frame runs as the `frame` row of gates.md says.
- **Re-entry** with the story folder already present: invoke `frame <story-dir>` instead, since `start-story` stops
  on an existing folder.

Done when `story.md` holds `## Frame` and `## Clarifications` (completion fact) and the story branch is checked out.

### 2. `de-risk`

First file the frame's uncertainties, which `start-story`'s stop leaves unfiled: for each entry on the Uncertainties
line of `story.md`'s frame without a ticket yet, file a wayfinder ticket under `issues/` with the `Type:` line, as
`frame`'s "Done when" hand-off describes, numbered after the highest number in both `issues/` and `issues/done/`;
the first one also creates `map.md`. A frame with no uncertainties files none and the phase is done.

Then invoke `de-risk <story-dir>`, stating in the prompt that `deliver` is the caller. Prototype verdicts and the
prototype shape are live in a supervised run; an `auto` run settles them per their gates.md rows. A `prototype` ticket
left without a verdict (by the user, or as ambiguous in `auto`) halts with `prototype-verdict`, the ticket and what is
ambiguous as the blocker.

Done when no `Type:`-carrying ticket is open in `issues/`.

### 3. `to-spec`

Invoke `to-spec <story-dir>`, stating in the prompt that `deliver` is the caller. Its seam check is live (in `auto`, the `seams` row of [gates.md](gates.md)). Done when the `to-spec` completion fact of [ledger.md](ledger.md) holds.

### 4. `to-tickets`

Invoke `to-tickets` with `.stories/<story>/spec.md`, stating in the prompt that `deliver` is the caller and that it
publishes to the story's `issues/` as [its step 5](../to-tickets/SKILL.md) defines for a `.stories/` story. Its breakdown quiz is live (in
`auto`, the `breakdown` row of [gates.md](gates.md)).

**Re-entry** with a `breakdown` line: when only some of the numbers its note lists exist in `issues/` or
`issues/done/`, halt with `tickets-partial`, the missing numbers as the blocker; a re-run would number its tickets
after the highest and duplicate the published ones. When none exist, run `to-tickets` again.

Done when the `to-tickets` completion fact of [ledger.md](ledger.md) holds.

### 5. `review-story`

At entry run `scripts/check` (output captured as in `review-code` step 3b); red halts with `check-red`. Settle the
story documents (see "Story documents"). Then invoke `review-story <story-dir> auto 6` in caller mode
([review-story caller-mode.md](../review-story/caller-mode.md)), handing over its four inputs: branch ruling (the
current branch, the story's own), the reviewer model from the ledger, the dirty-documents decision `commit`, and the
baseline result.

When the loop ends, record its decisions and handle any rows that need the user, as "Leftover rows" below says; then
continue.

Done when the completion fact holds: a `Kind = review` row, no `open` row, and no staleness.

### 6. `implement-story`

Guarantee its preconditions first, so none of its steps 0–3 asks; `implement-story` itself is unchanged:

- the story branch is checked out;
- the story documents are committed (`git status --porcelain -- .stories/<story>` lists nothing but the run logs);
- the baseline is green: run `scripts/check`; red halts with `check-red` (a skeleton is handed over as such);
- the reviewer model is the ledger's `reviewer model settled` value;
- the story review is fresh: the newest `Kind = review` row postdates every story edit, by the staleness test of
  "Before implementing a story" in `docs/agents/issue-tracker.md`, and no row is `open`. If not, re-enter the
  `review-story` phase first.

Then invoke `implement-story <story-dir>`, stating in the prompt: the branch is the story's own; the reviewers' model
(from the ledger); the story documents are committed; the baseline result; and that this run answers step 10's two
offers (story move, issue close) with "defer to close" without asking the user.

When the nested `review-code` loop ends, record its decisions and handle any rows that need the user, as "Leftover
rows" says. A stopped issue (unclear
seam, or a check failing twice) halts at the phase boundary, after the frontier and the review have run: `unclear-seam`
or `check-red`, naming the issue and its kept worktree and branch. A nested review whose end check fails beyond the baseline
(`implement-story`'s step-10 close gate) halts with `check-red` there too, even with no `open` row.
When `implement-story` reports no ticket commit after the review base (a re-entry after such a halt), it writes no
end check: append the phase-entry check (red already halted) to
`code-review.md` as a `check` row shaped as review-code's (`Date` the ISO datetime, `Reviewed` `@ <short sha the entry check ran on>`, `By` `scripts/check`,
`Findings` `—`, `Notes` "deliver phase-entry check: <green|skeleton>, nothing to review") and commit it alone as `Record phase-entry check at <short sha> (#<n>)` (the
row's `@ <sha>`, the tree the check ran on), so the newest end check
settles the completion fact.

Done when the completion fact holds.

### 7. `close`

1. Move each merged issue with no `open` finding against it, still in `issues/`, to `issues/done/` through "Closing an
   issue or story" in `docs/agents/issue-tracker.md`, and commit the moves alone, by name, as `Close implemented issues of story <n> (#<n>)`. Issues still open after this halt with `issues-open`, listing each with its reason.
2. **Issue close**: unless an `issue-close` line exists, ask whether to close the story's GitHub issue, showing the
   `gh issue close <n>` command; run it on a yes. Append `gate answered (gate=issue-close, by=user; <yes, closed |
   no>)`.
3. **Story move**: ask the user whether to move the story to `.stories/done/`. On a yes, append `gate answered
   (gate=story-move, by=user; yes)`; on a no, halt with `story-move`. An `auto` run follows the `story-move` row of
   [gates.md](gates.md).
4. Commit the ledger alone as `Delivery: close answers (#<n>)`, then `git mv .stories/<story> .stories/done/<story>`
   and commit it as `Close story <n> (#<n>)`.
5. Append `phase close done (.stories/done/<story>/)` to the moved ledger and commit it alone as `Delivery:
   close done (#<n>)`.

A story already under `.stories/done/` skips steps 3–4.

Done when the `close` completion fact of [ledger.md](ledger.md) holds.

### 8. Report

See "Final report".

## Leftover rows

Both review loops run `auto 6`, in both modes. Every loop's end, in either mode and the follow-up loop
of step 2 below included, records its decisions: for each row of the phase's record (`review.md` or `code-review.md`),
in row order, that is now `resolved`, `superseded` or `wontfix`, whose newest comment is not in that row at `<base>`,
and that has no `finding` line yet (a user's walk wrote its own; a resumed run skips what an interrupted one recorded),
append `gate answered (gate=finding, by=<who>; <row>: <outcome>)`. `<who>` is `auto` when that comment carries the
`auto:` mark ([address-code-review-findings](../address-code-review-findings/SKILL.md) "Auto mode"), and `user` otherwise (a walk whose own line
a crash lost, or a decision made by hand between runs). `<base>` is the phase base ("Phase base" in
[ledger.md](ledger.md)). Rows still `open` get none, since they halt or reach the walk below. Step 6 of
the start block runs the same recording whenever it validates `review-story` or `implement-story`, whatever the
outcome, so a run that died after a loop's last commit loses no line.
When one stops (limit or no progress) with rows that need the user, an
`auto` run does what the `finding` row of [gates.md](gates.md) says. A supervised run:

1. Walk them with the user: invoke `address-story-review-findings <story-dir>` or `address-code-review-findings
   <story-dir> <issues>` without `auto`. Each decision gets a `gate answered (gate=finding, by=user; <row>:
   <outcome>)` line.
2. Run one more caller-mode loop over the walkthrough's edits, which ends on a review: `review-story <story-dir> auto
   6` as in phase 5, or `review-code <newest code-review row's HEAD> auto 6` with `implement-story`'s five caller-mode
   inputs (story and issues, reviewers' model, baseline result, `(#<n>)` filter, Spec reviewer line). Caller mode
   exists only inside `auto`. Merged issues this review leaves with no open finding are moved by the close phase, not
   by re-running `implement-story` (which skips without a new ticket commit).
3. Rows still `open` after it halt with `review-loop-exhausted`; there is no second walkthrough. A failing check
   beyond the baseline halts with `check-red`.

## Story documents

When a phase boundary finds uncommitted story documents (`story.md`, `spec.md`, `map.md`, `issues/**`,
`artifacts/**`, `review.md`, `code-review.md`), follow the `dirty-story-docs` row of [gates.md](gates.md). Once
"commit" is recorded, commit them at each phase boundary, staged by name, as `Commit story <n> documents after <phase> (#<n>)`,
before the ledger commit.

## Halts

A halt stops the run at the phase boundary, crossing no gate:

1. Append `HALT: gate=<token>, blocker=<fact plus pointer>; resume: /deliver <story-dir>[ auto]` (token from
   [gates.md](gates.md)) and commit the ledger alone as `Delivery halt: <token> (#<n>)`.
2. Give the final report.

**Before the story folder exists** (a halt in the start block or in the `start-story` phase before scaffolding)
the HALT line is printed in chat only,
and nothing is written beyond the GitHub issue created at `issue-create`: no folder, no ledger. A chat-only halt
after `issue-create` names the new number in its blocker and resumes with `/deliver <n>`, never the idea. Its resume is `/deliver "<one smaller story's idea>"` (epic scope), `/deliver <n>`
once the user created the issue by hand (issue creation failed), the original `/deliver "<idea>"` (reviewer model or
`gh-auth`), `/deliver <n>` with the issue the user confirms (cross-repo issue), or `/deliver <n>` once the colliding
folder is resolved (slug).

A `moved-story-invalid` halt, chat-only or not, resumes with `/deliver <n>`, never the `.stories/done/` path the
user moves the folder away from: the number resolves the restored folder as ["Arguments"](#arguments) describes.

Every resume command, chat-only ones included, ends in ` auto` when the run halted in `auto` and carries no suffix for
a supervised run.

## Final report

One chat message:

1. The branch and the run's commits (short sha and subject).
2. Each phase run, with its outcome.
3. The review outcome of both loops, and any finding still needing the user.
4. Closed issues, and open ones with why (stopped ones with their worktree and branch).
5. Blockers, each with the exact resume command, and phase 0 warnings (standards age, skeleton check).
6. Whether the story moved to `.stories/done/` and the issue-close answer.
7. Every `by=auto` answer in the ledger, in file order, each with its gate and note, marking those this run wrote;
   "none" when there are none.
