# The delivery ledger, `delivery.md`

`.stories/<story>/delivery.md`: the `/deliver` run ledger. Append-only: earlier lines stay as written, never edited,
deleted or renumbered; a wrong line is answered by appending a correcting one, and the pair stays visible. It travels
with the story into `.stories/done/<story>/`.

## The file

Created lazily, on the run's first write once the story folder exists, with this heading and preamble:

```markdown
# <n>: delivery ledger

Ledger of `/deliver` runs for this story: append-only, one event per line,
earlier lines stay as written. What happens *inside* a phase lives in the
phase skill's own record — the implement phase in
`implementation.md`, story reviews in `review.md`, code
reviews in `code-review.md`. Recorded here: runs, phase brackets, gate
answers, halts.
```

A halt before the story folder exists writes no ledger: the HALT line is printed in chat only (see "Halts" in
[SKILL.md](SKILL.md)).

## Line grammar

```
line  := "- " stamp " " event
stamp := ISO-date [ "T" HH:MM ]
event := "run started (" run-args ")" " at " sha
       | "phase " phase " started" [ paren ]
       | "phase " phase " done" [ paren ]
       | "gate answered (gate=" gate ", by=" "user"|"auto" ["; " note] ")"
       | "HALT: gate=" gate ", blocker=" fact "; resume: " command
       | "reviewer model settled: " model [ paren ]
paren := "(" [ flag "; " ] note ")"
```

- One event per line, in chronological file order: position is the sequence, the stamp is for the reader. A note may
  wrap onto continuation lines indented two spaces; it is still one event.
- `T<HH:MM>` is required on a `run started` line whose date an earlier `run started` line already uses, optional
  elsewhere.
- `<sha>` is 7–10 characters.
- `gate` is a token from the [gate table](gates.md); one wait point, one token, in its `gate answered` line and its
  HALT line alike.

| Line | Shape | Written |
|---|---|---|
| run started | `run started (<mode>[, resume][, arg "<argument>"]) at <sha>` | after phase 0 passes; `<mode>` is `supervised` or `auto`; `resume` on every run after the story's first; `<sha>` is `git rev-parse HEAD` before this line's own commit |
| phase started | `phase <phase> started[ (re-entered; artifact: <fact>)]` | on entering a phase |
| phase done | `phase <phase> done (<what landed>[; <note>])` or `(derived: <fact>)` | when the phase's completion fact holds; the note names what landed (files, issues, branch), never just "ok" |
| gate answered | `gate answered (gate=<token>, by=user\|auto; <what the answer was>)` | right after the answer; one line per answer event (one per prototype ticket, one per finding). A per-item gate (`prototype-verdict`, `prototype-shape`, `finding`) starts its note with the item's ID and a colon: `ticket NN:`, `R<n>:` or `C<n>:` |
| HALT | `HALT: gate=<token>, blocker=<fact plus pointer>; resume: <command>` | always the run's last line |
| reviewer model settled | `reviewer model settled: <model> (<who said it>; orchestrator <model>)` | in the start block, when the model is settled or re-settled |

Phase names are the driven skills, a closed set: `start-story`, `de-risk`, `to-spec`, `to-tickets`, `review-story`,
`implement-story`, `close`. Phase 0 (readiness) has no line: it writes nothing, and a `run started` line implies it
passed.

`blocker=` is the fact a human needs plus its pointer (worktree, branch, review row), never the evidence. The resume
command is complete and copy-pasteable: `/deliver <story path from the repo root>` (one exception:
["Halts" in SKILL.md](SKILL.md#halts)), followed by ` auto` when the run
halted in `auto` and by nothing when it was supervised.

## State

Read each phase's **last** line, never a count of lines:

- **pending**: the phase has no line and every earlier phase's last line is a `done`;
- **interrupted**: its last line is a `started` (including a `re-entered` one). It is re-entered from the top of its
  skill, never treated as half-done;
- **done**: its last line is a `done`, its own or derived;
- **terminal**: `close` is done and its completion fact holds. There is no `run ended` line: every other clean end is a HALT.

A HALT is not an answer: its gate stays unanswered, so the next run asks it again. The next `run started` supersedes a
HALT; nothing clears it.

## Resumption

A resumed run appends lines and changes nothing above them.

- **Reset** by a new `run started`: which phase is in flight (the interrupted one is re-entered), the base `<sha>`, and
  the per-phase working state each skill re-derives anyway (frontier, review base, baseline check).
- **Never reset**: `gate answered` lines, `reviewer model settled` lines and all history. A gate answered in any run,
  in either mode, is answered for the story: when a re-entered phase reaches it, give the recorded answer instead of
  asking, and say so in chat. A per-item gate is matched by its token and the ID that leads its note. A gate with no line is unanswered, even if the phase that would ask it ran.
- **Mode is per run**, recorded on its `run started` line.
- An answer committed before a crash survives it; an uncommitted one is asked again.

## Derivation

Derivation decides **state**; the ledger decides **answers**. A line whose subject has an artifact counterpart — a
phase bracket, a `run started` base sha — is a claim the artifacts can overrule, and they win:

- the ledger says `done` but the completion fact is absent → append `phase <X> started (re-entered; artifact: <fact>)`
  and re-run the phase;
- the last line is `started` but the completion fact holds → append `phase <X> done (derived: <fact>)` and move on;
- the phase has no line, every earlier phase is `done`, and its completion fact holds → append `phase <X> done
  (derived: <fact>)` without running it, so a story begun before its first `/deliver` run (a new or empty ledger)
  resumes at the first phase whose fact is absent;
- `run started … at <sha>` no longer reachable from `HEAD` → the line stays; each consumer of the sha applies its own
  rule (an unreachable review base means a full review pass).

**Phase base**: the oldest commit that added a `phase <previous phase> done` event line to the ledger, matched by the
line grammar so a note quoting the phrase never counts,
taken from added lines only,
`git log --no-color --reverse -p --format='commit %h' -- .stories/<story>/delivery.md .stories/done/<story>/delivery.md | awk '!base && /^commit /{sha=$2} !base && /^\+- [0-9T:-]+ phase <previous phase> done( |$)/{base=sha} END{if(base)print base}'`.
The oldest, so a previous phase re-entered and completed again never moves it past decisions already made; a phase's
own lines ride its done commit, so they can't mark it. With no such commit (the line is not committed yet), the base
is the sha of the ledger's first `run started … at <sha>` line, so decisions made before delivery began never count. A record is read at the base under the story folder that existed
then (`git show <base>:.stories/<story>/<record>`, else `.stories/done/<story>/<record>`); a record absent at the base
under both, or a base that doesn't resolve (`git cat-file -e <base>^{commit}` fails), makes every decided row new.
Accepted limit: a decision left uncommitted when the first run started is logged `by=user` once committed, as made
during the run.

`gate answered`, `HALT` and `reviewer model settled` have no artifact counterpart and stand as written. Re-entering a
phase never halts by itself: its gates still ask or halt per the mode. For `implement-story`, `implementation.md`'s own
rules govern its events; only the bracket is derived here.

Completion facts, per phase. Every fact reads under the story's current folder, `<story-dir>`: `.stories/<story>/`, or
`.stories/done/<story>/` once moved. Once the folder is under `.stories/done/`, every phase is still validated;
`review-story`'s staleness test then runs as "Before implementing a story"
in `docs/agents/issue-tracker.md` defines it, with each `.stories/<story>` pathspec, exclusions included, repeated for
`.stories/done/<story>`, and its `issues/done/` filter replaced by this one: drop an `R100` whose two paths differ
only by the move (`.stories/<story>/` → `.stories/done/<story>/`), and a rename at any similarity from a file directly in the
active `…/issues/` folder (never `issues/done/`) into `…/issues/done/` (a closure, with or without the move, under any new name). Every other line counts, including
a rename between the two `issues/done/` folders below `R100`; edits that ride a closure rename go unseen, the
canonical test's accepted limit. A moved story whose phase before `close` fails its fact is never re-entered there, since the phase
skills resolve only `.stories/<story>/`: the run halts with `moved-story-invalid`, the phase and its failing fact as the
blocker, for the user to move the folder back (`git mv .stories/done/<story> .stories/<story>`) and resume.

| Phase | Done when |
|---|---|
| `start-story` | `<story-dir>/story.md` has a `## Frame` and a `## Clarifications` section |
| `de-risk` | every uncertainty on the frame's Uncertainties line has a ticket, and no `Type:`-carrying ticket is open in `issues/` |
| `to-spec` | `spec.md` exists, is non-empty (as `docs/agents/issue-tracker.md` defines it), and cites every closed `Type:`-carrying ticket (its `## Answer` or artifact) |
| `to-tickets` | a `breakdown` gate line exists, and every ticket number its note lists exists as a file in `issues/` or `issues/done/`; without the line, the phase is re-entered |
| `review-story` | `review.md` has a `Kind = review` row, no `open` row, and is not stale by "Before implementing a story" in `docs/agents/issue-tracker.md` |
| `implement-story` | every implementation issue is in `issues/done/` or merged on the story branch, a `code-review` row in `code-review.md` reaches the last ticket commit, and the newest end check after that row (a `check` row whose `Notes` start `loop end check:` or `deliver phase-entry check:`; a baseline row never counts; a story whose end check predates the marker re-enters the phase, which records a phase-entry check without re-reviewing, per SKILL.md phase 6) exists with a result of `green`, `skeleton` (phase 0 kept the warning for the report), or a red that fails nothing beyond the baseline; a `skipped: fresh green at <sha>` row counts through the row it names |
| `close` | `.stories/done/<story>/` exists and the ledger has an `issue-close` line |

`whats-next` also reads this table and overrides its `to-tickets`, `implement-story` and `close` rows; an edit here
considers both readers.

## Boundary with the phase records

The ledger holds one bracket per phase and the answers given above the phases. What happens inside a phase lives in
that phase's record: `implementation.md` (implement runs), `review.md` (story review passes and findings),
`code-review.md` (code review rounds and findings), the uncertainty tickets' `## Answer` and `map.md`. A summary of
rounds stays out of the ledger; `finding` lines are the exception, as answers (one per decided row, `by=user` or
`by=auto`), so the ledger alone shows what the run decided. The reviewer-model line is the one story-level answer kept here, since three phases
consume it.

## Commit shape

- **Staged alone, by name**: `git add .stories/<story>/delivery.md`, never a bulk add, so a ledger commit never carries
  story or code edits.
- **When**: with `run started` (`Start delivery run (#<n>)`), with each `phase … done` (`Delivery: <phase>
  done (#<n>)`) and with each HALT (`Delivery halt: <token> (#<n>)`). Other lines ride the next of these commits.
- **Trailers**: the commit policy's (`Assisted-by: AI`, plus `Co-Authored-By:` when the tool adds one).
  **No `Issue NN of story <n>` body line**: that line marks a ticket commit for `implement-story`'s review base, and
  a ledger commit must not look like one.
- `delivery.md` is a run log for the staleness tests of "Before implementing a story", so ledger commits never stale a
  story review.
