---
name: frame
description: "Use when an existing story has no settled frame, or when a frame settled in-session must be persisted to its story.md: draft a one-page scope (reading / touched areas / in / out / uncertainties), correct it with the user, and settle it with one grill round."
---

Work on an existing story's **frame**: a one-page agreement on what the story is,
which areas it touches, what is in and out, and which uncertainties need an
artifact before a spec can be written. You draft it; the user corrects it.
The frame is scope, not design: behavior, architecture, data model and
acceptance criteria wait for their artifacts and the spec. A point trivial
enough to settle now gets settled and recorded, the rest waits.
The `start-story` skill creates stories; this skill only updates an existing
story's frame. If given a bare key or a freeform idea without a story, ask
the user to run `/start-story`.

## Draft

Ground the draft first: read the existing story, its GitHub issue (if any, via
`gh issue view <n>`), the relevant `CONTEXT.md`/glossary, and the code of
the areas in doubt. Then write the whole frame in one pass and show it:

<frame-template>

## Frame

**Reading:** <one paragraph: what this is, for whom, the problem it solves>

**Touches:** FE / BE / infra / data / security — one line each, "none" where untouched

**In:** <bullets: what this story delivers>

**Out:** <bullets: what it explicitly does not deliver>

**Uncertainties:** <area → the artifact that retires it: mockup / datamodel sketch / spike / freeform (name what it is)>

If the corrected frame is plainly not one story, say so and let the user split.

</frame-template>

Ask for corrections, not answers: "what's wrong or missing here?" A user
correcting a draft is faster and more honest than a user answering a
questionnaire.

## Correct

Before asking your first question, load the `grilling` skill with the Skill
tool; every question in this skill uses its round format.

Work the corrections in rounds, at most three; each round ends by showing the
updated draft. A question is for where you're genuinely blocked. Splitting
the story stays the user's call; there is no gate.

## Grill the frame

When nothing is left to correct, run **one round** of the loaded `grilling`
skill against the settled draft: contradictions, silent assumptions, edge cases
the in/out list never considered. One round — the full design tree is worked
later, against the spec.

## Done when

- Every `In`/`Out` bullet is confirmed or corrected by the user
- Every uncertainty names its artifact, from the closed menu: mockup,
  datamodel sketch, spike, or a freeform escape (say what it is)

Then persist in the existing story and hand off:

- if its `story.md` is missing, start one with its `Authored:` header line,
  as the Conventions section of `docs/agents/issue-tracker.md` formats it
- `## Frame` into the story's `story.md` (not `spec.md`)
- the corrections and grill questions with their answers under
  `## Clarifications` in the same file, so later sessions see the original
  requirement, not just where it landed

The Uncertainties line is the de-risking plan. After framing, file each
uncertainty as a wayfinder ticket under the story's `issues/`, with a
`Type:` header line beside `Label:`:

- mockup, datamodel sketch and spike → `Type: prototype` (they resolve only
  on the user's verdict — the wayfinding artifacts `de-risk` presents)
- freeform → `Type: research`, unless its answer needs the user's reaction,
  then `Type: prototype`

Filing the first uncertainty ticket also creates the story's `map.md`
(Notes / Decisions-so-far / Fog), which the wayfinding Resolve step appends
to. All of it resolves before `to-spec` runs, and the spec cites the artifacts
it was settled from.
