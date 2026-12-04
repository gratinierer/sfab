---
name: whats-next
description: "Use when the user asks what comes next on a `.stories/` story. Reports where the story stands and the one next step, read-only, then offers to run it. Takes a GitHub issue number or a story directory; bare, it uses the current branch's `<n>-` prefix."
---

# What's next

Read a story's files and git history, name the phase it is at and exactly one
next step, then offer it. Up to the offer this skill is read-only: it writes
no file, makes no commit and runs no other skill. After a yes it does only
what "On a yes" lists.

## 1. Find the story

The argument is a GitHub issue number (`42`) or a story directory. Resolve a
path from the current directory first, then from the repository root
(`git rev-parse --show-toplevel`); a bare name is looked up under
`.stories/` and `.stories/done/`. A number matches
`.stories/<n>-*/` and `.stories/done/<n>-*/`. With no argument, take the
number from the current branch (`git branch --show-current`, its leading
`^[0-9]+-`). When nothing or more than one story matches, list
what you found and ask which story is meant; never guess.

Done when one story directory, `<story-dir>`, is fixed. Below, `<story>` is
its directory name and `<n>` its GitHub issue number.

## 2. Read the facts

Every fact is read from its owner, never restated here:

- **Phase completion facts**: the table under "Derivation" in
  [`../deliver/ledger.md`](../deliver/ledger.md) (relative to this skill's
  directory), for `start-story`, `de-risk`, `to-spec` and `review-story`.
  Check each fact in full; when one part fails, that phase's row in step 3
  fires, so the suggestion never advances past an unmet fact.
- **Overrides** of that table:
  - `to-tickets`: with a `breakdown` gate line in `delivery.md`, the
    ledger's fact; without one (no `delivery.md`, or no such line), done
    when an implementation ticket exists in `issues/` or `issues/done/`.
  - `implement-story`: done when every implementation issue is in
    `issues/done/`. An issue still in `issues/` is ready to close when it
    passes the per-issue close gate of "Closing an issue or story" in
    `docs/agents/issue-tracker.md`. The `deliver`-only end-check marker
    clause does not apply.
  - `close`: a story under `.stories/done/` is closed, with no audit of
    earlier phases.
  - Not used here: the moved-story validation, its staleness-filter
    variant, and the phase-base bookkeeping.
- **From `docs/agents/issue-tracker.md`**: an empty spec ("Conventions");
  implementation ticket, `Type:` ticket, frontier, claim and `Blocked by`
  ("Wayfinding operations"); a stale review ("Before implementing a
  story"); an issue that changes code and the close gate ("Closing an issue
  or story").
- **An issue's own commits**: `git log --format=%h --grep='^Issue <NN> of story <n>$' HEAD`.
  Run it only when a step 3 row's test needs it, never up front. Only HEAD
  counts, so the commit facts are those of the checkout this runs in: the
  story's integration branch is not recorded anywhere, and no branch-name
  rule finds it reliably. Step 4 names that checkout.
  A commit is reached by a `code-review` row when it is an ancestor of, or
  equal to, the end of that row's range.

## 3. Pick the row

First match wins, top to bottom. Started issues are finished (reviewed,
addressed, closed) before `/implement-story` is offered for unstarted ones.
The **Kind** column picks the ending in step 4.

| # | State found | Phase | Suggestion | Kind |
|---|---|---|---|---|
| 1 | `<story-dir>` is under `.stories/done/` | `close` | closed, nothing next | none |
| 2 | the last line of `delivery.md` is a `HALT` line | `deliver` halted | that line's `resume:` command, for the user to type | none |
| 3 | no `## Frame` or no `## Clarifications` in `story.md` (legacy: `spec.md` without `story.md` counts as framed) | `start-story` | `/frame <story>`: it settles the frame with a grill round and writes both | command |
| 4 | an uncertainty on the frame's Uncertainties line has no ticket | `de-risk` | file the unticketed uncertainties as tickets, then `/de-risk` | action |
| 5 | an open `Type:` ticket on `de-risk`'s frontier (unblocked and unclaimed), or a claimed `prototype` ticket awaiting its verdict | `de-risk` | `/de-risk <story>` | command |
| 6 | open `Type:` tickets, none of them on that frontier (a claimed `research` ticket left by an interrupted run, or a blocked one) | `de-risk` | name each waiting ticket: a blocked one, claimed or not, names its open prerequisite; an unblocked claimed one can be unclaimed (delete its `Claimed: yes` line) to rerun | none |
| 7 | `spec.md` missing or empty, or not citing every closed `Type:` ticket | `to-spec` | `/to-spec <story>` | command |
| 8 | a `breakdown` ledger line some, but not all, of whose listed tickets exist | `to-tickets` | name the missing numbers as the blocker, as `deliver`'s `tickets-partial`: a re-run would duplicate the published tickets | none |
| 9 | a `breakdown` ledger line none of whose listed tickets exist (whatever other tickets exist), or, without that line, no implementation ticket | `to-tickets` | `/to-tickets .stories/<story>/spec.md` | command |
| 10 | no `Kind = review` row in `review.md`, or the review is stale | `review-story` | `/review-story <story>` | two-variant |
| 11 | an `open` row in `review.md` | `review-story` | `/address-story-review-findings <story>` | two-variant |
| 12 | an open issue that changes code, whose last code-changing commit no `code-review` row naming that issue reaches | `implement-story` | `/review-code <base> issue <NN> of story <n>`; `<base>` is the parent of that issue's oldest commit not reached by such a row. A docs-only issue never needs it | two-variant |
| 13 | an `open` row in `code-review.md` | `implement-story` | `/address-code-review-findings <story>` | two-variant |
| 14 | an implementation issue still in `issues/`, with commits of its own, that passes the close gate | `implement-story` | close it: run the repo's check, then move it to `issues/done/`. Never `/implement-story`, which skips an issue without new ticket commits | action |
| 15 | an open implementation issue with no commits of its own, at least one of them `ready-for-agent` with every `Blocked by` met (as `implement-story` picks its frontier) | `implement-story` | `/implement-story <story>` | command |
| 16 | open implementation issues with no commits, none of them runnable | `implement-story` | name the blocker: a `ready-for-human` or `needs-*` label, or a `Blocked by` on another story's open issue | none |
| 17 | everything above done, folder not under `.stories/done/` | `close` | move the story to `.stories/done/`, then the `gh issue close` offer | action |

Done when the first matching row is picked.

## 4. Report

Print these four lines, plain short sentences, no markdown links:

```
Story: <story-dir>
Phase: <phase>
Evidence: <what was read and found>
Missing: <the fact that fails>
```

When this run searched for an issue's own commits (step 2), `Evidence`
names the checkout they were read from (`commits read from <branch>`, or
`detached <short sha>`). When that branch doesn't carry
the `<n>-` prefix, is an `impl` or `proto` branch ("Worktrees" in
`docs/agents/issue-tracker.md`), or HEAD is detached, it adds "run from the
story's integration branch for commit facts".

Then end with exactly one closing line, picked by the row's kind and
worded as given:

- **command**: "Story is at phase <phase>. Next would be `/<Z> <args>`
  (<one-line reason>). Shall we continue with it now?"
- **two-variant**: "Story is at phase <phase>. Next would be <step>: a)
  `<a command>` (<a gloss>), or b) `<b command>` (<b gloss>). Which one,
  or none?" The b) command is the row's suggestion with every argument
  filled in (`/review-story 42-login`, never a bare `/review-story`);
  a) appends the `auto` argument (`/review-story 42-login auto 3`):

  | Suggestion | a) appends | a) gloss | b) gloss |
  |---|---|---|---|
  | `/review-story`, `/review-code` | ` auto 3` | reviews and fixes the findings for up to 3 rounds, committing as it goes, and asks you only about what needs a human | one review pass |
  | `/address-story-review-findings`, `/address-code-review-findings` | ` auto` | works through them unattended, committing per finding, and leaves open what needs you | walks them with you one at a time |

- **action**: "Story is at phase <phase>. Next would be <the action>.
  Shall we continue with it now?"
- **none**, no question:
  - row 1: "Story is closed, nothing next."
  - row 2: "A `/deliver` run halted. Type this to resume it: `<resume
    command>`" (`deliver` can't be invoked by the model, so this skill
    never offers to run it).
  - rows 6, 8 and 16: "Story is at phase <phase>. Blocked: <the blocker>.
    Nothing to run until that changes."

## 5. On a yes

Anything other than the answers below ends the run; the offer stands as the
record.

- **command**: a yes runs Z in this session as the user's explicit
  invocation.
- **two-variant**: "a" or a plain yes runs a), "b" runs b), in this session
  as the user's explicit invocation. Picking a) counts as typing `auto`, per
  the `auto` exception in "Review file" of `docs/agents/issue-tracker.md`;
  every guard of `auto` stays.
- **action**, and only this:
  - row 4: run `frame`'s filing step for the unticketed uncertainties only,
    then end with "**The uncertainty tickets are filed.** Next would be
    `/de-risk <story>` (retire them with artifacts). Shall we continue with
    it now?"
  - row 14: run `scripts/check` first, if the repo has one. On a failure,
    show its output, move nothing and offer nothing. On a pass, or with no
    check, move the issue per "Closing an issue or story" and nothing
    else.
  - row 17: move the story directory per "Closing an issue or story", then
    ask separately whether to close the GitHub issue, showing the exact
    `gh issue close <n>` command; run it only on a yes.
