---
name: setup-project
description: "Configure this repo for stories/issues-based work tracking: local-markdown stories under `.stories/`, GitHub issues for story numbering and commit references, a repo commit policy, triage labels, domain doc layout, and a git repository with a `.gitignore`. Run once before first use of the other engineering skills."
disable-model-invocation: true
---

# Setup Project

Scaffold the per-repo configuration that the engineering skills assume. This
is a fixed, opinionated layout, not a menu of issue trackers:

- **Issue tracker**: always local markdown, organised as **stories** (one
  GitHub issue each) containing numbered **issues**, under `.stories/`. A
  story folder holds `story.md` (frame, clarifications, `Authored:`),
  `spec.md`, `review.md`, `code-review.md`, `implementation.md`,
  `delivery.md`, `issues/` and `artifacts/`, plus `map.md` when it uses
  wayfinder tickets (the seeded `issue-tracker.md` describes them)
- **GitHub**: the repo's GitHub issues, whose numbers name story directories,
  branches and commit subjects, looked up and created with `gh`
- **Commit policy**: how agents commit, push and create issues in this repo
- **Triage labels**: the strings used for the five canonical triage roles
- **Domain docs**: where `GLOSSARY.md` and ADRs live, and the consumer rules
  for reading them
- **Git**: a repository (`git init` on the user's yes) and a `.gitignore`
  with a base block plus `github/gitignore` templates for the repo's languages

This is a prompt-driven skill, not a deterministic script. Explore, present
what you found, confirm with the user, then write.

## Process

### 1. Explore

First check for a repository: `git rev-parse --is-inside-work-tree`.

- **Not a repository**: propose `git init -b main` and run it only on a yes.
  On a no, carry on and warn that `/review-code`, `/implement-story` and the
  commit policy need git. Commit nothing here; step 5 offers the commit.
- **Inside a parent repository** (`git rev-parse --show-toplevel` is not the
  current folder): ask whether to set up at that top level (recommended) or
  to `git init` a nested repository here.

Then look at the repo to understand its starting state. Read whatever
exists; don't assume:

- `git remote -v` and `.git/config`
- `gh auth status`, and `gh repo view --json nameWithOwner,hasIssuesEnabled`
  when a GitHub remote exists
- `.gitignore` at the repo root
- Language markers, for the `.gitignore` templates: `pyproject.toml` or
  `requirements*.txt` (Python), `package.json` (Node), `pom.xml` (Maven),
  `build.gradle*` (Gradle), `go.mod` (Go), `*.tf` (Terraform)
- `AGENTS.md` at the repo root: does it exist? Is there already an
  `## Agent skills` section? (This skill always targets `AGENTS.md`; it never
  creates or edits `CLAUDE.md`.)
- `GLOSSARY.md` and `GLOSSARY-MAP.md` at the repo root
- `CODING_STANDARDS.md` and `SECURITY_RULES.md` at the repo root: do they exist?
- `docs/adr/` and any `src/*/docs/adr/` directories
- `docs/agents/`: does this skill's prior output already exist?
- `.stories/`: a sign this skill (or a compatible convention) is already in use
- Monorepo signals: a `pnpm-workspace.yaml`, a `workspaces` field in
  `package.json`, or a populated `packages/*` with its own `src/`

### 2. Present findings and ask

Summarise what's present and what's missing. Take the sections in order. One
section, one answer, then the next. Lead each section with the recommended
answer so the user can accept it in a word.

**Section A: GitHub repo.**

> Explainer: Stories are named `<n>-<slug>` after their GitHub issue number,
> and the commit policy puts `(#<n>)` on every commit subject. The skill needs
> to know which GitHub repo holds the issues.

Propose the repo `gh repo view` found (`<OWNER/NAME>`) and ask the user to
confirm it or name another. With no GitHub remote, ask for `<OWNER/NAME>`;
if there is none yet, leave the placeholder in `docs/agents/github.md` and
tell the user to fill it in once the repo exists. If `gh auth status` fails,
ask the user to run `! gh auth login` and carry on; nothing in this step
needs the API except the label below. If issues are disabled on the repo,
say so: stories need them.

Once the repo is settled, offer to create the `AIassisted` label the commit
policy puts on every agent-created issue: `gh label create AIassisted
--description "Created with AI assistance" --force`. On a no, or when `gh`
isn't logged in, skip it; the commit policy creates it on the first issue.

Record the repo in `docs/agents/github.md` (seed: [github.md](./github.md)).

**Section B: Triage label vocabulary.** Always runs: the stories/issues
folder design needs the label vocabulary regardless.

Ask exactly one question:

> Do you want to keep the default triage labels? (recommended: **yes**)

The defaults are the five canonical roles, each label string equal to its
name: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`,
`wontfix`. On **yes**, write them as-is. Only if the user says no, usually
because they already use other names, collect the overrides.

**Section C: Domain docs.** Default to **single-context** (one `GLOSSARY.md` +
`docs/adr/` at the repo root). This fits almost every repo; write it without
asking.

Offer **multi-context** (a root `GLOSSARY-MAP.md` pointing to per-context
`GLOSSARY.md` files) only when exploration found monorepo signals. Then
confirm which layout they want.

**Section D: `.gitignore` languages.** List the languages the markers
showed and ask the user to confirm, add or remove; in a repo with no
markers, ask which languages it will use. Each one gets its template from
`github/gitignore` (step 4).

### 3. Confirm and edit

Show the user a draft of:

- The `## Agent skills` block to add to `AGENTS.md`
- The contents of `docs/agents/github.md`, `docs/agents/commit-policy.md`,
  `docs/agents/issue-tracker.md`, `docs/agents/triage-labels.md`, and
  `docs/agents/domain.md`
- The skeletons of `CODING_STANDARDS.md` and `SECURITY_RULES.md` that will be
  created, and which of the two already exist and are left alone
- The `.gitignore` blocks: the base block and one header line per language
  template (not the templates' full text), or, for an existing file, only the
  lines it lacks

Let them edit before writing.

### 4. Write

Always edit `AGENTS.md` at the repo root (create it if it doesn't exist).
Never create or edit `CLAUDE.md`. If an `## Agent skills` block already
exists, update its contents in place rather than appending a duplicate; don't
overwrite user edits to the surrounding sections.

The block:

```markdown
## Agent skills

### Issue tracker

Stories and issues as local markdown under `.stories/`, stories named
`<n>-<slug>` after their GitHub issue number. See
`docs/agents/issue-tracker.md` and `docs/agents/github.md`. New GitHub issues
are always labeled `AIassisted` and self-assigned on creation — see
`docs/agents/commit-policy.md`'s "Whenever a new GitHub issue is created"
section, which applies regardless of which skill or flow created the issue.

### Commit policy

Commits, pushes and issue creation follow `docs/agents/commit-policy.md`. It
wins over any global commit policy a session also loads, including its
issue number for the commit subject and its AI trailer, which names no tool.

Every dependency between tickets goes on the `Blocked by:` line, written as
`<story>#<NN>` when it's in another story, such as `2-identity-api#13`. See
"Blocking" in `issue-tracker.md`.

### Triage labels

[one-line summary of the label vocabulary]. See `docs/agents/triage-labels.md`.

### Domain docs

[one-line summary of layout: "single-context" or "multi-context"; `GLOSSARY.md` and `docs/adr/` are created lazily]. See `docs/agents/domain.md`.

### Reference files

When a kind of knowledge keeps being rechecked or has no home, add a small file
under `docs/`, with a pointer here saying when to read it.

### Start-of-task: check for a ticket, start new stories via `/start-story`

Before starting any **non-ad-hoc** task (i.e. not a trivial one-off like a
typo or a single-line config tweak), check whether a `.stories/<story>/issues/`
ticket already covers it. If not, ask the user to start one with
`/start-story` before writing code — the tracker should capture the original
requirement, not just leftovers filed at the end. Its GitHub issue is created
after framing, per `issue-tracker.md`.

If the user names a bare GitHub issue (`#42`, `42`, or an issue URL) and no
matching `.stories/` folder exists, ask the user to run `/start-story <n>`;
for a freeform idea without an issue, `/start-story "<idea>"` — the door is
user-invoked, so agents route through it by handing the invocation back to
the human, never by running the flow themselves. The canonical flow is
"Starting work from a bare GitHub issue" in `issue-tracker.md`.

`/deliver` is the sole exception to handing the invocation back: the typed
`/deliver <idea | n | story-dir>` **is** the user invoking that door for
every phase skill the run drives (see "Delivering work").

### Before implementing a story

Before writing code for any issue in a `.stories/` story, read that story's
`review.md` and **stop and ask** if any of these hold: there is no
`review.md` or it has no `Kind = review` journal rows (never reviewed —
recommend `/review-story`); any finding has status `open`; or
the review is stale, judged against the newest `Kind = review` row
(`walkthrough` rows do not count, since a walkthrough edits the documents
without re-examining them) by the sha test in `docs/agents/issue-tracker.md`
"Before implementing a story": story changes (not `story.md` or a run log —
`delivery.md`, `implementation.md` or `code-review.md`) since the row's
`Reviewed` sha, uncommitted edits (not `story.md` or a run log), or an
unreachable sha; rows without a sha use the date test. Proceed only on
the user's explicit go-ahead. Work through open findings with
`/address-story-review-findings`. See `docs/agents/issue-tracker.md`, sections
"Review file" and "Before implementing a story".

### Implementing work

When asked to implement a story or spec (not an ad-hoc task), pass the
gate in "Before implementing a story" first. Then recommend the user run
`/implement-story <n>`, which implements a whole story in one run, and ask
whether to run it that way or for you to implement directly. For a ticket
outside `.stories/`, no gate applies: point to `/tdd` and `/review-code`
instead. The skill can only be started by the user. If the user chooses to
implement directly, do so.

A `/deliver` run settles the recommend-and-ask above: the run counts as the
user starting `/implement-story` (see "Delivering work"). So does a yes to a
next-step offer naming `/implement-story` (from `review-story`, an address
skill or `/whats-next`). Both legalize the invocation only: the gate in
"Before implementing a story" and every stop inside the skill stay.

### Delivering work

A `/deliver` run counts as the user's explicit invocation of every phase skill
it drives (`/start-story`, `/frame`, `/de-risk`, `/to-spec`, `/to-tickets`,
`/review-story`, `/implement-story`, and the review/address skills they nest):
the typed `/deliver` command is the ask. It legalizes invocation only — it
answers no gate and waives no stop rule. Every stop-and-ask, halt and
confirmation inside those skills applies unchanged, in supervised mode as well
as in `auto`, where only the documented `auto` substitutions apply. An
epic-scope split notice always halts for the user to pick the smaller story,
`auto` included — product scope is the user's call. Push, PR, deploy and
closing the GitHub issue are never driven; each keeps its own explicit ask.
Outside a `/deliver` run nothing here changes: the doors named here stay
user-invoked.

### Before closing an issue

An issue whose commits touch files outside `.stories/` and `docs/` needs a
`/review-code` before it moves to `done/`: a `code-review` row in the story's
`code-review.md` that reaches its last such commit, and no finding against it
still `open`. Work through findings with `/address-code-review-findings`. See
`docs/agents/issue-tracker.md`, sections "Code review file" and "Closing an
issue or story".

### End-of-task: keep ADRs and issues current

Before ending a task, check whether what you actually did was
**architecturally significant**: a new technology/library choice, or a
reversal or amendment of a prior ADR. A convention binding across teams or
contexts does not count on its own. If so:

- **New decision**: add a new ADR under the relevant `docs/adr/` (root for
  system-wide, `<context>/docs/adr/` for context-scoped — see `domain.md`),
  only if it meets all three criteria in the `domain-modeling` skill's
  `ADR-FORMAT.md`, and write it in that format. Everything else, including
  its "Not an ADR" list, belongs in the story's `spec.md`.
- **Amends a prior decision**: follow the Amendment rule in `ADR-FORMAT.md`;
  a reversal or replacement is a supersession, below.
- **Supersedes a prior decision**: never edit an old ADR's Decision section
  in place. Add the new ADR, then mark the old one's Status line
  `Superseded by ADR-000X` for a whole replacement, or
  `Accepted, <part> superseded by ADR-000X` for a part — ADRs are immutable
  history, not living docs.
- **Left work deferred/unfinished**: file it as a `.stories/<story>/issues/`
  ticket (see `issue-tracker.md`), not just a code comment or chat note —
  otherwise it's invisible to the next session/agent.

This is a trusted convention, not a CI-enforced gate — there's no automated
check for "was this architecturally significant", so judge it yourself, and
err toward filing the issue when in doubt.
```

Then write the docs files using the seed templates in this skill folder as a
starting point:

- [github.md](./github.md): GitHub repo link + lookup/create conventions
- [commit-policy.md](./commit-policy.md): commits, pushes and issue creation
- [issue-tracker.md](./issue-tracker.md): stories/issues local markdown
  tracker
- [triage-labels.md](./triage-labels.md): label mapping
- [domain.md](./domain.md): domain doc consumer rules + layout

If a docs file already exists (`docs/agents/*.md`), don't overwrite it. Diff it
against its seed and offer the differences one file at a time, writing only
what the user accepts.

Also create `scripts/check` from [check-skeleton.sh](./check-skeleton.sh) if
the repo has none, and make it executable. It is the one check command the
review skills run before and after code changes. If the repo already has one,
leave it alone. It must stay quiet: no output on success, only the failing
step's output on failure. If the repo has its own build/test commands, offer to fill the
skeleton in from them.

Also create `CODING_STANDARDS.md` and `SECURITY_RULES.md` at the repo root
when missing. Never overwrite an existing one; leave it as it is. Each is an
empty skeleton: a title, an HTML comment saying what belongs in the file, and
the line `Last reviewed: YYYY-MM-DD`. The placeholder date does not parse and
the body is empty, so `/review-code` warns that the minimal-change baseline is
the only standards source (and stops for `SECURITY_RULES.md`) until the user
fills the file and sets the date.

```markdown
# Coding standards

<!-- Repo-specific conventions the Standards axis of /review-code checks against. The codebase-design skill's MINIMAL-CHANGE.md applies everywhere; add only what is specific here. -->

Last reviewed: YYYY-MM-DD
```

For `SECURITY_RULES.md`, use the title `# Security rules` and the comment
`<!-- Hard rules the Security axis of /review-code checks. -->`.

Also write `.gitignore` at the repo root: first the base block from the seed
[gitignore](./gitignore), then one block per language confirmed in Section
D, headed `### <Lang> (github/gitignore) ###` and fetched from
`https://raw.githubusercontent.com/github/gitignore/main/<Lang>.gitignore`
(`<Lang>` is `Python`, `Node`, `Maven`, `Gradle`, `Go` or `Terraform`). If a
fetch fails, write the base block alone and tell the user which templates
are missing. If `.gitignore` already exists, never overwrite it: append only
the lines it lacks, under the same headers, and only those the user accepts.

### 5. Done

Tell the user the setup is complete and which engineering skills will now
read from these files. Mention they can edit `docs/agents/*.md` directly
later; re-running this skill is only necessary if they want to change the
GitHub repo or restart from scratch. Also mention that implementing goes
through `/implement-story`, and that `/deliver` drives the whole pipeline from
idea to closed story ("Delivering work" in the `## Agent skills` block).

Say plainly that `GLOSSARY.md` and `docs/adr/` were not created: they start
empty, so `/domain-modeling` creates them when the first term or decision is
settled, and the skills that read them proceed silently until then.

Remind the user that `CODING_STANDARDS.md` and `SECURITY_RULES.md` are empty
skeletons (unless they already existed). They should fill both and set
`Last reviewed:` to a real date. `/review-code` refuses to run until
`SECURITY_RULES.md` is filled and dated; an unfilled `CODING_STANDARDS.md` only
warns, and the minimal-change baseline is then the only standards source.

Finally, ask whether to commit the files this run wrote, and wait for the
answer. On a yes, stage only those files by name, never `git add -A`, and
commit them as the seeded `docs/agents/commit-policy.md` describes: its branch
and issue-number rules, then the AI trailer. Without a repository (`git init`
declined), skip the question. Never push.
