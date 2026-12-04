---
name: address-code-review-findings
description: "Walk through a story's open code-review findings one at a time, in dialogue with the user (or, with `auto`, without interaction): decide each one, optionally fix it, and record the outcome in the story's `code-review.md`. Use when asked to go through, work through, or address code-review findings, or before closing an issue whose findings are still open. For producing the findings, use `review-code`; for a story's planning review, use `address-story-review-findings`."
---

# Address Code Review Findings

Work through the open rows of a story's `code-review.md`, one finding at a time, with the user. `review-code`
produces the findings; this skill consumes them. Sibling of `address-story-review-findings` (same for `review.md`),
same shape: one item, a decision, an optional change, a commit, then the next.

Conventions: `docs/agents/issue-tracker.md`, sections "Code review file" and "Closing an issue or story".

## Modes

- **Interactive** (default): everything below applies as written.
- **`auto`**: the user passes `auto` (e.g. `/address-code-review-findings 2-identity-api auto`, or says "auto"). The
  agent decides and fixes each finding itself, without asking. The ask-and-wait rules below are lifted *only* where
  "Auto mode" says so. The CLI's autopilot mode is **not** `auto`: without the explicit `auto` argument, ask and wait.
- **`nocommit`**: in either mode, make no commits; leave every change uncommitted and say so at the end. Without it,
  the skill commits per finding (see "Committing").
- **Inside a review loop**: `/review-code <fixed-point> auto [X]` runs this skill as its address pass, with `auto`.
  Everything below applies, except the in-loop finish in "Finishing".

## Finding the story

1. An argument, if given: a story number (`2`), a story directory name (`2-identity-api`), or a path, optionally with issue numbers to limit the walk
   to findings against them (`2-identity-api 05`), and optionally the keywords `auto` and `nocommit`, which are never a story
   or an issue.
2. Otherwise infer from the current branch: `2-identity-api-birth-evolve-self-and-reclaim` → `.stories/2-*/`.
3. Otherwise, or if more than one story matches, **ask**. Never guess between two stories.

If the story has no `code-review.md`, or no `Kind = code-review` journal rows, stop: nothing to address. Recommend
`/review-code` first.

## Walking the findings

Take rows with status `open`, in ascending `C<n>` order, one at a time, limited to the named issues if any. Rows that
are `resolved`, `wontfix` or `superseded` are history: skip them, unless the user names one to reopen it.

For each finding, re-read what it is about first (it may be days old and already dead; a `Possible` finding is a
judgement call, so say so). Read only what the finding needs: when `Affects` names `spec.md` or an issue, read the
section its description cites (heading or quoted line) plus its enclosing section, and the whole file only when the
finding cites no locatable part. With a `:line` in `Affects`, a window around that line is enough.
Then write **one plain chat message** in which nothing hides anything else, with these blocks in this fixed order:

1. **Header**: the finding's ID (`C<n>`) and `of <open count>`, the axis (`standards`, `spec` or `security`), and the affected files.
2. **Finding**: the problem in plain words, with the current state of the file quoted.
3. **Why it matters**: the cost if ignored.
4. **Recommendation**: one of the six outcomes, the concrete change that would be made, and why. The Options block repeats it, marked `(recommended)`.
5. **Options**: the numbered answer options, as the `decision-form` skill defines them (load it with the Skill tool):
   the six outcomes below, in the order of the table, each listed only when its precondition holds.

Show no overview table before or between findings; the count in the header is the only overview. In an interactive
pass, even in autopilot mode, ask and wait. After a decision, make the change, commit, report the change in one or two
lines plus the commit sha (unless `nocommit` is set), then present the next finding as a separate message.

`auto` is unchanged: decide per "Auto mode" and carry on, without this message.

### The six outcomes

Every finding ends in exactly one of these, and every one gets a dated note in the row's `Comments`:

| Outcome | Status becomes | What you do |
|---|---|---|
| **Fix now** | `resolved` | Make the change, run the relevant check, then record what you changed and the check. |
| **File it** | `resolved` | Only when the work belongs to another issue. Create a story issue `issues/NN-<slug>.md` carrying the work; the comment points at it. |
| **Already fixed** | `resolved` | Only with evidence from the tree. Verify against the tree first, then record the evidence, such as a commit. |
| **Superseded** | `superseded` | Only when a recorded decision kills the finding. Name the decision or change that killed it. |
| **Waive** | `wontfix` | Only on the user's explicit say-so; record their reason, not yours. |
| **Leave open** | `open` | Add a dated comment saying what is still blocking it, move on. |

A judgement-call smell is often rightly waived, but only the user can waive it. **File it** suits work another issue
will do, such as a deployed check that belongs to a smoke script.

### Advisories

`advisory` rows (recorded, not owed; the test is `../codebase-design/MATERIALITY.md`, relative to this skill's directory) are not `open`, so the walk above skips them and the six outcomes are unchanged. After the last material finding, interactive mode presents all advisories as **one trailing batch**, **defaulted-ignored**: a short list (`C<n>`, axis, `Affects`, description with its `failed test:` reason), no per-row ritual and no answer needed. An objection to a row flips it to `open`, and it is then walked as a finding. Security findings are never advisory.

Promoting an `advisory` to `open`, or demoting an `open` row to `advisory`, is the **user's power alone**, exercised by direct instruction (an objection to the batch, or a command during the walk). It is a user command outside the six outcomes, not an outcome: record it as a dated `Comments` note with the user's reason, and commit it like a treated finding. No agent path, `auto` included, demotes an `open` row or promotes an advisory on its own; `auto` ignores advisories.

## Making changes

This skill **may** edit the code, the tests and the story documents. The guard:

- No change without an explicit user instruction **for that specific finding**. A general "yes, fix things" is not
  consent for the next eight.
- Suggest freely; apply only when told. Even in autopilot mode, ask and wait.
- Keep each change minimal and scoped to the finding in hand.
- **Run the cheapest check that covers the change**, such as one test file, after every finding that changed code.
  If it fails, interactive mode shows the failure and asks; `auto` follows "Auto mode". Never mark a finding
  `resolved` over a failing check.
- **Run the repo's `scripts/check` once at the end** of a standalone walkthrough, before the walkthrough row's commit,
  unless the freshness rule in `review-code` step 3b says a green run is still fresh
  (output captured: read only the exit code and, on failure, the last ~40 lines; skip if the repo has none), and
  report a failure as needing the user. Inside a review loop the loop runs it once at its end instead.

## Committing

Commit after every treated finding, without asking, in both modes, unless `nocommit` was given. Running this skill is
the explicit ask to commit, per the exception in `docs/agents/commit-policy.md`.

- **Before the first finding**, check once:
  - the branch, per `docs/agents/commit-policy.md`. If it has no `<n>-` prefix, or the story isn't
    the branch's own and the owner hasn't ruled that its commits go here, ask then, not mid-walk;
  - the story's documents (`story.md`, `spec.md`, `issues/**`, `code-review.md`). If any has uncommitted changes, offer to commit
    them first as `Commit story <n> documents before review (#<n>)`. If the user declines, carry on as `nocommit`.
- **One commit per treated finding.** Every outcome writes a dated comment, so every treated finding gets a commit,
  including those that only edit `code-review.md` (filed, waived, superseded, left open). A finding the user stopped
  before treating gets none, nor does one `auto` skips as still waiting (see "Auto mode"). This keeps the history
  bisectable.
- **Stage only the paths this finding touched**, by name. Never `git add -A` or `git commit -a`. If a code file the fix
  needs already has unrelated uncommitted edits, don't fix it: **Leave open** with a comment saying so, and list it at
  the end as needing the user.
- **Subject** `Address C<n>: <short outcome> (#<story>)`, such as `Address C13: return 404 for unknown handles (#2)`.
  The body carries the finding; trailers follow `docs/agents/commit-policy.md`.
- **Never push** without an explicit instruction.

## Finishing

When every open finding has been handled, or the user stops:

1. Append **one** journal row to `code-review.md`, with `Kind` = `walkthrough`: `Findings` = `0 new, 3 resolved,
   2 still open`; `Notes` = "walkthrough, not a review pass". A walkthrough changes code without re-reviewing it, so
   it never counts as a `code-review` row. Commit the row on its own, as `Record walkthrough of story <n> code review (#<n>)`, unless `nocommit`.
2. Summarise in chat: what was resolved, what was filed as issues, what is still open and why.
3. **Say what the closing gate still needs.** An issue closes only when no finding against it is open and a
   `code-review` row's range reaches its last commit outside `.stories/` and `docs/`. Fixes made here are new
   commits, so name the range a fresh `/review-code` must cover, such as `e2b740c..HEAD`.
4. If findings were filed as new issues, remind the user those issues are themselves unreviewed. If the walkthrough
   edited `spec.md` or `issues/`, say the story's `review.md` is now stale for the implementation gate.

**Inside a review loop**, do step 1 only, then hand back to `/review-code` with: each finding's outcome and why, which
findings need the user (rows skipped as still waiting included), which issues were filed, whether `spec.md` or
`issues/` were edited, and whether the pass made **progress**, meaning it changed a file other than `code-review.md`
and kept the change. The loop runs the next review and names the range itself, so don't.

## Auto mode

`auto` is the user's standing instruction to fix findings without asking, so the "explicit instruction for that
specific finding" guard and the ask-and-wait rules (decision, change) are satisfied for the outcomes below.
Everything else keeps its guard.

For each open finding, in order, still re-reading the current state first:

- **Fix now / File it / Already fixed**: choose and apply the recommended outcome yourself, each change minimal and
  scoped to the finding. Prefer **File it** when the work belongs to another issue, and **Already fixed** only with
  evidence from the tree.
- **Superseded**: apply when a recorded decision or later change clearly kills the finding; name it.
- **Never waive.** `wontfix` still needs the user's explicit say-so and their reason, judgement-call smells included.
  In auto mode a finding you would waive stays **Leave open**, with a dated comment saying why.
- **Leave open** anything ambiguous, anything that needs a product or design decision the story doesn't record, and
  anything whose fix would be destructive or reach beyond the story and the code it names.
- **Leave open important findings**, too, even when the fix looks clear: a security or cost risk, a fix that would
  change an ADR, or one that would rewrite a story's scope. The comment says which, and why the user should decide.
- **Mark what waits on the user.** A comment that leaves a finding open for the user (ambiguity, a design decision, a
  waiver, an important finding) starts, after its date, with `needs the user (<HEAD short sha>):`. One left open
  because its file had unrelated edits, or its check failed, starts `blocked:` instead: that can clear without anyone
  touching the row.
- **Skip what still waits.** A row whose newest comment is a `needs the user (<sha>):` note, and whose `Affects` files
  have no commits since `<sha>` (`git log <sha>..HEAD -- <files>` is empty), is not treated again: no comment, no
  commit. List it as still waiting. Interactive passes never skip: the user settles these rows there.
  - **The files**: split `Affects` at commas and drop any `:line`. Read an issue number as that issue's file in
    `.stories/<story>/issues/` or `issues/done/`, and `spec.md` as `.stories/<story>/spec.md`. Read any other part as
    a path, and resolve it to the one tracked file it names, in full or as a path suffix (`git ls-files`
    matching `*<part>`). Every part must be unchanged for the row to be skipped.
  - **Fallback**: a part that resolves to no tracked file or to several (prose, a glob, an ambiguous partial path)
    counts as changed, so the row is treated as usual.
- **Record each outcome** with a dated `Comments` note, and run the cheapest relevant check for any code you changed.
  **The `auto:` mark**: a note deciding the row (`resolved`, `superseded`) starts, after its date, with `auto:`, so a
  reader and `/deliver` can tell an auto decision from a user's. This is the one definition; other skills link here.
- **A failing check**: revert that finding's change by restoring only the paths it touched (`git restore --
  <paths>`, and delete files it created), never a blanket reset. Leave the finding open with a comment quoting the
  failure, commit only that comment, and list it as needing the user. A reverted change is not progress. If the
  loop's baseline `scripts/check` already failed and the user chose to run without check gating, don't revert for a
  failure the baseline already showed.
- **Commits**: as in "Committing", one per treated finding, unless `nocommit`. Never push.

Finish as in "Finishing", with `Notes` = "auto walkthrough, not a review pass", and add to the chat summary an
explicit list of every autonomous decision (finding, outcome, why), findings left open first, each with why it needs
the user. Inside a review loop, hand back as "Finishing" says instead.
