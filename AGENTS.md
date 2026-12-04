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

Default vocabulary: `needs-triage`, `needs-info`, `ready-for-agent`,
`ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` plus `docs/adr/` at the repo root, both
created lazily. See `docs/agents/domain.md`.

### Reference files

Check `docs/aws-facts.md` when a story, review or change relies on AWS
behaviour, and update its row whenever you confirm or disprove a fact.

Apply `docs/api-design.md` when a story, review or change adds or changes an
API route.

Update `docs/restart-after-a-stop.md` when a change adds a kill switch step or
renames what its commands look up.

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

### Skills

The skills this repo's workflow uses live in `.claude/skills/`, and win over
any global skill of the same name. Their sources are in
`.claude/skills/VENDORED.md`. A skill there calls only skills that are also
there. See `docs/adr/0005-skills-live-in-the-repo.md`.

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
  history. Rewriting or merging them happens only when the owner asks for it
  in a special case, as in `docs/adr/0001-initial-architecture.md`.
- **Left work deferred/unfinished**: file it as a `.stories/<story>/issues/`
  ticket (see `issue-tracker.md`), not just a code comment or chat note —
  otherwise it's invisible to the next session/agent.

This is a trusted convention, not a CI-enforced gate — there's no automated
check for "was this architecturally significant", so judge it yourself, and
err toward filing the issue when in doubt.

### Personal overrides

@AGENTS.local.md

`AGENTS.local.md` is gitignored and optional: each contributor's own rules,
which override this file where they conflict.
