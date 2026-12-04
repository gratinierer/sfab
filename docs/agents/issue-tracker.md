# Issue tracker: Stories (Local Markdown)

Work is organised in **stories** (each tied to a GitHub issue) containing
numbered **issues**, all tracked as markdown files under `.stories/`.

## Story workflow

`start-story` → `de-risk` → `to-spec` → `to-tickets` → `review-story` → `implement-story` → close

Each step's skill owns its details. What each step leaves in the story folder:

- `start-story`: `story.md` (frame and clarifications) and an empty
  `review.md`; then the uncertainty tickets, filed by `frame`.
- `de-risk`: each uncertainty ticket's `## Answer` and its `artifacts/`.
- `to-spec`: `spec.md`.
- `to-tickets`: implementation issues in `issues/`.
- `review-story`: `review.md`; `address-story-review-findings` treats its
  findings.
- `implement-story`: the code, `implementation.md` and `code-review.md`.
- close: issues in `issues/done/`, the story in `.stories/done/` (see
  "Closing an issue or story").

A workflow skill the user invoked ends with "X is done. Next would be Z.
Shall we continue with it now?"; a yes runs Z. When Z is a review or
`address-*` step, it offers two variants instead, a) with `auto` and b)
without, and names the reply that picks each. Any other reply ends the run.
Invoked by another skill, it prints only a `Next:` statement. `/whats-next`
reads a story's files and names the step that comes next.

## Conventions

- One story per directory: `.stories/<n>-<slug>/`, e.g.
  `.stories/42-improve-onboarding/`. The `<n>` prefix is the number of the
  GitHub issue this story corresponds to (see `github.md`); `<slug>` is
  short, kebab-case, and meaningful on its own. It may differ from the
  `<n>-<title-slug>` branch `gh issue develop` creates — both share the
  `<n>-` prefix, which is what everything matches on. Create that issue the
  same way as any other (`gh issue create --title "<summary>" --body
  "<body>" --label AIassisted --assignee @me`, per
  `commit-policy.md`'s "Whenever a new GitHub issue is created"
  section — applies here too, not just inside the commit flow) — a
  `.stories/` directory is purely a local organisational grouping, the
  GitHub issue backing it is a plain issue like any other. The numbered
  `issues/NN-*.md` files below stay local; they don't get GitHub issues.
- A story directory holds, at its root: `story.md` (the cheap, churnable
  record: an `Authored: <ISO date> by <model or "human">` line on top, then
  `## Frame` and `## Clarifications`), `spec.md` (decisions only, citing
  `story.md`, issue `## Answer`s and artifacts; written **last**), `review.md`,
  `code-review.md`, `implementation.md` (the `implement-story` run log),
  `delivery.md` (the `deliver` run ledger), `issues/` and `artifacts/` — plus `map.md` when the story uses wayfinder
  tickets. A story may exist frame-only (`story.md` plus issues) while its
  uncertainties are de-risked. The story spec is `.stories/<story>/spec.md`;
  it is **empty** when it has no non-whitespace content.
- Implementation issues are one file per ticket at
  `.stories/<story>/issues/<NN>-<slug>.md`, numbered from `01`, never a single
  combined tickets file.
- **State is folder location, not an in-file field:**
  - Open issues sit directly in `.stories/<story>/issues/`.
  - Closed issues — whether completed or `wontfix` — move into
    `.stories/<story>/issues/done/`. There is no separate "won't fix" folder;
    the reason lives in the file's triage label, not the folder.
  - A whole story closes the same way: once it's finished (all issues done,
    or the story itself abandoned), move the entire `.stories/<story>/`
    directory into `.stories/done/<story>/`.
- While an issue is open, its triage role is recorded as a `Label:` line near
  the top of the file (see `triage-labels.md` for the role strings). This is
  separate from open/closed state, which is folder-based only.
- Comments and conversation history append to the bottom of the file under a
  `## Comments` heading.

## When a skill says "publish to the issue tracker"

Create a new story directory under `.stories/` (with a `story.md`) if none
already covers this work, and/or a new numbered issue file under its
`issues/`.

## When a skill says "fetch the relevant ticket"

Read the file at the referenced path. The user will normally pass the path,
or the story/issue identifiers, directly.

## Starting work from a bare GitHub issue

Run this flow via the `/start-story` skill.

A `/deliver` run drives this flow as the user's own invocation of
`/start-story` (see AGENTS.md, "Delivering work"). Step 8's stop stands: the
flow still scaffolds `story.md` only and continues to nothing; a `/deliver`
run proceeds through its own later phases, never from inside this flow.

If the user names a bare GitHub issue — `#42`, an issue URL, or
`owner/repo#42`; a plain `42` only when they're clearly asking to start work
on it ("work on 42") — and no `.stories/<n>-*/` directory exists yet,
scaffold one before proceeding:

1. **Existing folder check first.** If `.stories/<n>-*/` already exists,
   stop here — reference its `story.md`/`spec.md`/`issues/` instead of fetching or
   grilling again. Match on the full number plus the trailing `-`, so `4`
   never matches `42-…`.
2. **Repo mismatch.** `#42` and `42` always mean this repo (see
   `github.md`). If a URL or `owner/repo#42` points at a different repo,
   fetch it anyway — cross-repo references happen — but warn the user which
   repo it resolved to and confirm before scaffolding.
3. **Fetch the issue** with `gh issue view <n> [-R owner/repo] --json
   title,body,state,labels,comments,parent`: title, body, labels, state, the
   last 5 comments, and — if it has a parent issue — that parent's number and
   title only (a one-line reference; don't fetch the parent's own
   body/comments).
4. **Derive the slug** as a short kebab-case form of the summary, show it to
   the user, and let them confirm or edit it before creating
   `.stories/<n>-<slug>/`.
5. **Seed `story.md`** from the fetched content (GitHub issue link, Goal
   from the title/body), and create an empty `review.md` beside it from the
   template in the `review-story` skill (see "Review file" below). An absent
   `review.md` is the signal "never reviewed", so scaffolding always writes
   the empty one rather than leaving the file out. Add an
   `Authored: <ISO date> by <model or "human">` line to `story.md`'s header —
   `review-story` uses it to avoid having a story reviewed by the model that
   wrote it (see "Review file").
6. **Frame it.** Use the `frame` skill, starting from the fetched facts:
   draft the one-page scope, let the user correct it, settle it with one
   grill round against the draft. This is a conversation, not a solo pass —
   never answer the user's own questions for them.
7. **Persist the result**: the settled `## Frame` into `story.md`, and the
   corrections and grill questions with their answers as a `## Clarifications`
   section appended to `story.md` (not just the conclusions) so later sessions
   see the original requirement, not just where it landed.
8. **Stop there.** This scaffolds `story.md` only; `spec.md` is written last,
   after the frame's uncertainties are resolved. The stop is the default; a
   yes to `start-story`'s next-step offer lifts it. What comes next is
   filing the uncertainty tickets, owned by `frame`, when the frame lists
   any, else `/to-spec`.

## Frame

A story starts frame-first. The `frame` skill drafts a one-page agreement
on the reading, the touched areas, what is in and out, and the
uncertainties; the user corrects it, and one `grilling` round settles it.
Every uncertainty names the artifact that retires it (mockup, datamodel
sketch, spike, or a freeform escape), and each becomes a wayfinder ticket
that resolves before `spec.md` is written; the spec cites the artifacts it
was settled from. This is a gate: `to-spec` stops while any `Type:`-carrying
ticket is still open in `issues/`. Work them with `/de-risk`, or drop one by
closing it as Out (`## Answer`, `wontfix` label, moved to `issues/done/`).

`story.md` holds the frame (see "Conventions"). Frame churn never stales a
spec review (the staleness test in "Before implementing a story" ignores
`story.md`). Before spec'ing, read `story.md` and the issues'
`## Answer`s. A story without a `## Frame` in `story.md` has never been
framed: frame it before grilling it deeply or spec'ing it.

## Review file

Every story directory has a `review.md` beside its `story.md` and `spec.md`,
created empty when the story is scaffolded. It is written by the `review-story` skill
(`/review-story`) and holds two tables:

- a **review journal** (`Date`, `Kind`, `Reviewed`, `By`, `Findings`,
  `Notes`), one row per pass, newest last. `Kind` is `review` or
  `walkthrough`. `Reviewed` is the commit sha the pass reviewed (`HEAD` when it
  started, at least 10 characters) and the baseline of the next delta pass and
  of the implementation gate; never `working tree` (legacy rows may still say
  so);
- a **findings table** (`#`, `Status`, `Axis`, `Affects`, `Description`,
  `Comments`), one row per finding.

Rules:

- **Rows are never deleted and never renumbered.** A fixed finding flips to
  `resolved` with a dated comment; it does not disappear. The table is the
  audit trail, the journal is the history of passes.
- **Statuses**: `open`, `resolved`, `wontfix` (consciously accepted, only on
  the user's say-so), `superseded` (made irrelevant by a later decision
  rather than fixed), `advisory` (recorded, not owed: a finding that fails
  the cite-or-name test of `codebase-design/MATERIALITY.md`; it is not
  `open`, so no gate counts it, and it needs no user say-so). Only the
  reviewer classifies a new finding as `advisory`, with a one-line
  `failed test:` reason in the row; only the user promotes it to `open`
  or demotes an `open` row to `advisory` (never a `rules` row: see review-story's `rules-axis.md` "Findings"), and the agent
  records the flip with the user's reason. Security findings are never `advisory`.
- **Axes**: `factual`, `consistency`, `completeness`, `convention`,
  `staleness`, `rules` (a decision that breaks a `SECURITY_RULES.md` rule or
  contradicts an Accepted ADR) — see the `review-story` skill for what each one
  covers.
- **Anyone may flip a row to `resolved`.** An agent that fixes finding `R4`
  while implementing issue `02` updates `R4` there and then, dated.
  `/review-story` audits those flips on its next pass — re-checking every
  closure made since the last `Kind = review` row and reopening the original
  row if the evidence does not hold — but it is not the only thing allowed to
  make them.
- Only `/review-story` writes findings; its review steps never edit `story.md`,
  `spec.md` or the issue files. A wrong `spec.md` becomes a finding, and fixing it is a
  separate step: `/address-story-review-findings`, run by the user or by the
  `auto` loop below.
- **Acting on findings** is `/address-story-review-findings`: it walks the
  open rows one at a time with the user, like `github-pr-review` does with PR
  comments. Each finding ends as fixed, filed as a new story issue, waived,
  superseded, or explicitly left open — never silently. That skill *may* edit
  the story and the code, but interactively only on a per-finding go-ahead:
  a blanket "yes, fix things" is not consent for the next eight findings.
  It commits each treated finding without asking, and `/review-story`
  commits `review.md` after each pass, unless the user said `nocommit`; see the exception in `commit-policy.md`.
  - **`auto` exception**: when the user passes an explicit `auto` argument,
    that is standing consent and the skill works through the findings
    unattended. The guards stay: it never waives (a `wontfix` always needs
    the user's own reason, so a finding it would waive stays open), never
    pushes, and leaves anything ambiguous, destructive or important (a
    security or cost risk, an ADR change, a scope change) open rather than
    guessing. A row still waiting on the user since an earlier pass, with
    nothing changed, isn't treated again, so it gets no comment and no commit.
    Running under the CLI's own autopilot is **not** `auto` — only the
    typed argument is. Picking a) at a next-step offer that displays the
    `auto` command counts as typing it; every guard above stays. See the
    skill for the full rules.
  - **The `auto` loop**: `/review-story <story> auto [X]` reviews, runs the
    `auto` walkthrough, and reviews again, up to X walkthroughs (default 3),
    always ending on a review. It asks everything up front and reports what
    needs the user at the end. See the skill's "Auto mode".
- **Reviewer independence**: `story.md` carries an
  `Authored: <ISO date> by <model or "human">` line. A model may not review a
  story it wrote — `/review-story` dispatches the pass to a different model
  instead, and records both in the journal's `By` column. Human-authored
  stories are exempt, except in the `auto` loop, where every review runs on a
  model other than the author's and the orchestrator's. Prefer a different
  vendor family; a different model of the same family is the fallback.

## Code review file

A story's code reviews are recorded in `.stories/<story>/code-review.md`, beside `review.md`. The repo's
`review-code` skill (`/review-code`) creates it on its first run and writes every run's findings to it, so they
outlive the conversation. It holds the same two tables as `review.md`:

- a **review journal**, one row per pass, newest last. `Kind` is `code-review` for a `/review-code` run or
  `walkthrough` for a pass of `/address-code-review-findings`, or `check` for the `scripts/check` run before a review
  (a fact about the tree: the gates read only `code-review` rows). `Reviewed` names the issues and the commit range,
  such as `04, 05 @ 862ddba..e2b740c`, and `By` names the reviewers' model and the code's author, which differ:
  `/review-code` runs its reviewers on a model other than the one that wrote the code.
- a **findings table**, with IDs `C1`, `C2` and so on, never reused, and `Axis` as `standards`, `spec` or `security`. The three
  axes stay apart and aren't ranked against each other.

The statuses and the rules for rows are those of the review file, `advisory` included: rows are never deleted or renumbered, `wontfix`
needs the user's own reason, and anyone may flip a row to `resolved` with a dated comment. Acting on the findings is
`/address-code-review-findings`, which walks the open rows one at a time with the user, or unattended with `auto`.
Both skills commit their own work without asking unless told `nocommit`: `/review-code` the record file, the
walkthrough each treated finding. `/review-code <fixed-point> auto [X]` loops review and `auto` walkthrough up to X
times (default 3), re-reviewing only the fix commits and always ending on a review; see its "Auto mode".

## Before implementing a story

Before writing code for any issue in a story, check that story's `review.md`
and **stop** — surface the problem and wait for the user's explicit go-ahead —
in any of these three cases:

1. **No `review.md`, or an empty one** (no journal rows with `Kind` =
   `review`): the story has never been reviewed. Tell the user and recommend
   `/review-story` first.
2. **Any row with status `open`**: list them and ask whether to address them
   first, waive them, or proceed anyway.
3. **Stale review**: the story moved since the newest `Kind = review` journal
   row. Ignore `walkthrough` rows here — a walkthrough edits the documents
   without re-examining them, so counting it would let its own edits certify
   themselves. Recommend a fresh `/review-story` pass when any of these holds:
   - The row has a sha in `Reviewed` and this lists a line:
     `git diff -M --name-status <Reviewed-sha>..HEAD -- .stories/<story> ':!.stories/<story>/review.md' ':!.stories/<story>/story.md' ':!.stories/<story>/delivery.md' ':!.stories/<story>/implementation.md' ':!.stories/<story>/code-review.md' | grep -vP '^R\d+\t[^\t]+\t.*/issues/done/'`.
     `review.md` is excluded so the review's own commits don't count, and
     `story.md` because frame churn must not stale a spec review, and the run
     logs (`delivery.md`, `implementation.md`, `code-review.md`) so a run's own
     ledger and log commits don't either; edits to
     `spec.md` and `issues/**` count. Renames
     into `issues/done/` are filtered out at any similarity, because closing an
     issue renames it and deletes its `Label:` line; closing an issue does not
     make a review stale, while any other change, including a rename elsewhere,
     does. Don't use `git diff --quiet`: it exits 1 on a rename. Accepted
     limit: an edit made in the same commit as the close goes unseen by the
     gate; the next review reads it through its delta.
   - The story has uncommitted or untracked edits:
     `git status --porcelain -- .stories/<story>` lists anything other than
     `review.md`, `story.md` and the run logs (`delivery.md`,
     `implementation.md`, `code-review.md`). The sha test only sees commits and `git diff` can't see
     untracked files.
   - The recorded sha is not an ancestor of `HEAD`
     (`git merge-base --is-ancestor <sha> HEAD` fails, e.g. after a rebase or
     squash): the gate can't prove the story unchanged. The remedy is a full
     `/review-story` pass.
   - The row has no sha (legacy, including `working tree`): fall back to the
     date test — `spec.md` or any file under `issues/` (not `story.md`)
     modified after the row's date.

This is a stop, not a log line. Do not proceed on the assumption that a
warning the user may never read counts as consent — but do proceed
immediately once they say so, including a blanket "proceed anyway".

`/implement-story <n>` implements a whole story in one run: it applies this
gate first, then works the story's `ready-for-agent` issues one at a time,
reviews what it merged with `/review-code ... auto` and closes only what that
review leaves clean.

## Closing an issue or story

Move the file (or whole directory, for a story) into the sibling `done/`
folder. The move itself is the record — don't also add a status field. When
a story moves to `.stories/done/` and its GitHub issue is still open (it
normally closes via `Closes #<n>` in the merged PR), offer to run
`gh issue close <n>` — never close it without asking. Delete
the `Label:` line when moving a completed issue; only `wontfix` keeps its
label, since it records why the issue was closed. A file in `done/` without a
`Label:` line is therefore completed.

**An issue that changes code needs a code review before it closes.** It changes
code when any of its commits touch files outside `.stories/` and `docs/`.
Before moving it to `done/`:

- the story's `code-review.md` has a `code-review` journal row naming the
  issue, whose range reaches the issue's last such commit, so code added after
  a review needs another run; and
- no finding against the issue is `open`. Marking one `wontfix`, on the user's
  say-so, or filing it as an issue unblocks it.

This applies to issues closed from 2026-11-04 on, starting with
`2-identity-api#05`. Story `14-agent-skills`, which builds the rule, is exempt.
It gates closing, not starting: starting work is the review file's gate.

## Worktrees

This is the one place that defines worktree paths and branch names; skills
point here instead of restating them. Every path carries the story number, so
two stories never collide. `<repo>` is the repository directory name.
Start a new story via `/start-story`; the story's worktree paths and branch
names live in the table below.

| Purpose | Path | Branch | Made by | Removed by | Branch after |
|---|---|---|---|---|---|
| `story` | `../<repo>-<n>` | the story branch | the user | the user, after the story merges | the user's call |
| `impl` | `../<repo>-impl-<n>-<NN>` | `impl/<n>-<NN>-<slug>` | `implement-story`, one per issue | the merger, after the merge | deleted once merged; kept with its worktree when the issue is stopped |
| `proto` | `../<repo>-proto-<n>-<NN>` | `proto/<n>-<NN>-<slug>` | `prototype`, whether started directly or by `de-risk` | `prototype`, after capture | kept, local; pushed only when the user asks to push |

A standalone `/prototype` with no story or ticket uses
`../<repo>-proto-<slug>` on `proto/<slug>`, with the same lifecycle.

- One worktree per ticket. Within one story, builds run sequentially: parallel
  worktrees would each build and check cold and contend for CPU and disk.
  Text-only subagents (no build) may run in parallel.
- The `story` worktree is the documented way to work two stories in parallel:
  one session per story worktree, each running `/implement-story` there.
- **Parallel-story caveat**: parallel stories each build cold and share the
  machine's CPU, disk and any fixed port or local DB schema their
  `scripts/check` uses. Running two is the user's call; merge conflicts
  between them surface at PR time.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a file with one **child** file per
ticket, scoped to a story.

- **Map**: `.stories/<story>/map.md` (the Notes / Decisions-so-far / Fog body).
- **Child ticket**: `.stories/<story>/issues/NN-<slug>.md`, numbered from `01`.
  A `Type:` line in the header block (where `Label:` lives) records the ticket type
  (`research`/`prototype`/`grilling`/`task`).
- **Blocking**: a `Blocked by: NN, NN` line near the top. A ticket is
  unblocked when every file it lists is in `issues/done/`. A ticket that
  depends on another story's ticket names it as `<story>#<NN>`, such as
  `Blocked by: 01, 2-identity-api#13`, and that one counts as done once
  `.stories/<story>/issues/done/<NN>-*.md` exists, or
  `.stories/done/<story>/issues/done/<NN>-*.md` once the whole story is done.
  Every dependency goes on this line, never only in prose, so a frontier scan
  can check it.
- **Frontier**: scan `.stories/<story>/issues/` (excluding `done/`) for files
  that **carry a `Type:` line in the header block** (like `Label:`, not a prose mention) and are unblocked and unclaimed; first by
  number wins. Tickets without `Type:` are implementation issues owned by
  `implement-story`, which in turn skips `Type:`-carrying tickets.
- **Claim**: set a `Claimed: yes` line near the top and save before any work.
- **Resolve**: append the answer under an `## Answer` heading, move the file
  into `issues/done/`, then append a context pointer (gist + link) to the
  map's Decisions-so-far in `map.md`.
