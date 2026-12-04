---
name: de-risk
description: "Retire a story's frame uncertainties with artifacts (mockup, datamodel sketch, spike, research) before any spec is written. Use only when the user, or an agent acting on the user's explicit request, asks to retire a story's uncertainties or run `de-risk`; never start it unasked, for example on a passing mention of open questions."
---

# De-risk

Each open uncertainty in a story's `story.md` frame is already a wayfinding
ticket under `.stories/<story>/issues/`, with a `Type:` header line and the
artifact it needs (see `frame`). This skill builds those artifacts and gets
the user's verdict on them, so the spec is written from answers, not guesses.
No review gate sits before it: frames and artifacts are cheap, validated by
their answers and by the user's corrections. The spec is where review gates.

Arguments: the story (number, directory name or path).

## 1. Generate

1. Take every open uncertainty ticket on the frontier: a `Type:`-carrying
   file in `issues/` (not `done/`), unblocked and unclaimed, per "Wayfinding
   operations" in `docs/agents/issue-tracker.md`.
2. For each one, set `Claimed: yes` in the header block and save, then
   dispatch **one subagent** with the role brief matching the ticket's named
   artifact (below). Independent tickets run in parallel.
3. Each subagent writes its artifact under `artifacts/<NN>-<slug>/` in the
   story directory (see "Outputs") and reports where.

`research` tickets resolve here: write the `## Answer` citing the artifact
and resolve (see "Outputs"). `prototype` tickets stay claimed, with the
artifact linked, until step 2.

## 2. React

Present each `prototype` ticket to the user, one at a time:

- the question it answers;
- how to see it: a mockup or diagram rendered in chat (mermaid); a logic spike as one double-clickable HTML file; a UI
  spike as one start command run in the spike's worktree, such as
  `pnpm proto-<n>-<NN>`;
- then ask the verdict with the `decision-form` skill.

Write the `## Answer` (the decision and a link to the artifact) and resolve
only after the verdict is recorded. A recorded verdict is the user's, or one
with provenance `by=auto`: a calling run (a `/deliver` `auto` run) settled
it instead of asking, because the artifact answers the question
unambiguously, and the `## Answer` says so on a line
`Verdict by=auto: <why the artifact settles it>`. An ambiguous verdict is
never recorded `by=auto`. A `prototype` ticket without a recorded verdict
stays in `issues/` and claimed.

## Role menu

The briefs are closed and live here. A role that does not fit goes to the
freeform brief.

- **`mockup`** — You are a UI designer. Answer the ticket's question with a
  low-fidelity mockup of the screen or flow: layout, the elements on it, the
  states that matter (empty, error, full). Write it as text, an ASCII sketch
  or a mermaid diagram source, with a short list of the open design choices.
  Use only what the ticket and the story's `story.md` say; invent no
  requirements.
- **`datamodel sketch`** — You are a schema sketcher. Answer the ticket's
  question with the entities, their key fields and relations, the
  cardinalities, and what each design choice costs. Write it as text: a
  mermaid ER diagram source plus a short table of trade-offs. Read the
  existing schema first and extend it; do not redesign what the story leaves
  alone.
- **`spike`** — Delegate to the `prototype` skill; "what a spike is" lives
  there, including its worktree, branch, capture and push rule
  (`prototype` rule 6). Spikes run one at a time, since each builds; only
  the text roles (`mockup`, `datamodel sketch`) may run in parallel.
- **freeform** — The ticket names an artifact none of the three roles
  produces. Build exactly that, as committed text, within the ticket's
  question.

**Text roles stay text.** A `mockup`, `datamodel sketch` or freeform that
needs to run or ship assets **is a spike**: same ticket, the spike brief, a
worktree, a `proto/` branch and the README pointer. On reclassification flip
the ticket's `Type:` header line to `prototype`, so the React verdict, and
the spike's capture after it, govern even a reclassified `research`
freeform.

## Outputs

- **Artifact body**: `artifacts/<NN>-<slug>/` in the story directory, one
  subfolder per artifact, never loose files in `artifacts/`. A pure-text
  artifact (ASCII mockup, mermaid source) lands there as a file too.
- **Text only.** Commit only text files under `artifacts/`; no binary or
  generated file, freeform included. A diagram is committed as its source
  and rendered when viewed. Anything that cannot be text
  is a spike: point at its branch instead.
- **Spike**: its code stays on its `proto/` branch and never enters
  `artifacts/`. Its subfolder holds a `README.md` naming the branch, the
  question and the verdict, the context pointer `prototype` rule 6 asks for.
- **Verdict**: the issue file's `## Answer`, the decision plus the link to
  the artifact.
- **Frame impact**: an answer that changes scope (Touches, In, Out) adds a
  `Frame impact: <what changes>` line to its `## Answer`. `de-risk` never
  edits `story.md`; `/to-spec` carries the line into the spec.
- **Resolve** (wayfinding "Resolve"): after `## Answer`, move the ticket file
  into `issues/done/`, else the frontier scan re-claims it and `Blocked by`
  still counts it; then append the context pointer (gist + link) to
  Decisions-so-far in the story's `map.md` (created by `frame` with the first
  uncertainty ticket).

## Done when

- every frontier uncertainty ticket is claimed and dispatched;
- every `research` ticket is answered and in `issues/done/`;
- every `prototype` ticket either carries a recorded verdict (the user's,
  or an unambiguous one `by=auto`) in its `## Answer` and is in
  `issues/done/`, or is still claimed with its artifact linked;
- `artifacts/` holds text files only, one subfolder per artifact;
- no worktree is left behind, and nothing is pushed unless the user asked to push.

Commits this skill makes follow `docs/agents/commit-policy.md` and
stage named paths only.

## Report

End the run with this report, and no report file:

1. A table with one row per ticket this run touched: `#` / Question /
   Answer / Status. Answer is a one-line gist ending in the artifact's
   absolute filesystem path as plain code, or the ticket's when there is no
   artifact. Status is ✅ resolved, ⏳ your verdict, or 🚧 blocked. No
   markdown links; they don't render in the CLI. Tickets from earlier runs
   are not listed; `map.md` covers them.
2. **Frame impacts**: each `Frame impact:` line this run recorded, as
   written.
3. **Found outside scope**: each item found that belongs elsewhere, with an
   offer to file it on the story it belongs to. Invoked by another skill,
   list the items without the offer, so nothing waits for an answer.
4. A closing line with `map.md`'s absolute path as the lasting index.

Then the ending in "Requires / Next".

## Requires / Next

Requires: the story's uncertainty tickets, filed by `frame`. With none open
in `issues/`, say so and end, with no question. Next: `/to-spec`, once no
uncertainty ticket is open.

When this run leaves none open, end with "**`de-risk` is done.** Next would
be `/to-spec <story>` (write the spec from the answers). Shall we continue
with it now?" A yes runs it in this session as the user's explicit
invocation; anything else ends the run. While any stays open, the report
says which and the run ends there. Invoked by another skill (its prompt
names the caller, such as `deliver`), make no offer and end with only
`Next: /to-spec` once none is open.
