---
name: to-tickets
description: "Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker (edges as text in one file per ticket locally, or native blocking links on a real tracker). Use only when the user, or an agent acting on the user's explicit request, asks to break a spec into tickets or issues; never start it unasked, for example before the spec is approved."
---

# To Tickets

Break a plan, spec, or conversation into a set of **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it.

In this repo the issue tracker is `docs/agents/issue-tracker.md` and the triage label vocabulary is `docs/agents/triage-labels.md`. Read both.

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If the user passes a reference (a spec path, an issue number or URL) as an argument, fetch it and read its full body and comments, after the spec gate below when it names a `.stories/` story.

**Spec gate.** When the input is a `.stories/` story, check its `spec.md`. If it is missing or empty (as `docs/agents/issue-tracker.md` defines it), stop and ask: say which, that `/to-spec` writes it, and ask whether to break down without a spec anyway. Continue only on the user's explicit override, then work from the conversation and any non-empty spec, never fetching a missing one. The gate checks the spec only, not open uncertainty tickets (`to-spec` owns those). Input outside `.stories/` is ungated.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Ticket titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify ticket; green is promised only there.

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:

- **Title**: short descriptive name
- **Blocked by**: which other tickets (if any) must complete first
- **What it delivers**: the end-to-end behaviour this ticket makes work

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
- Should any tickets be merged or split further?

Iterate until the user approves the breakdown.

### 5. Publish the tickets to the configured tracker

Publish the approved tickets. **How** depends on the tracker `docs/agents/issue-tracker.md` describes; the tickets are the same either way, only the shape of the blocking edges changes:

- **Local files, for a `.stories/` story** → write one file per ticket at `.stories/<story>/issues/<NN>-<slug>.md`, as `docs/agents/issue-tracker.md` defines, in dependency order (blockers first). Number after the highest number in both `issues/` and `issues/done/`, so a closed ticket's number is never reused. Use the story ticket template below: a `Label:` line from the triage vocabulary, and a `Blocked by: NN, NN` line for each ticket with prerequisites (another story's ticket as `<story>#<NN>`), per "Blocking" in `issue-tracker.md`.
- **Local files, for other input** → write one file per ticket under `.scratch/<feature-slug>/issues/<NN>-<slug>.md`, numbered from `01` in dependency order (blockers first). Each file's "Blocked by" lists the numbers/titles it depends on. Use the local ticket template below: one ticket per file, never a single combined file.
- **A real issue tracker (GitHub, Linear, …)** → publish one issue per ticket in dependency order (blockers first) so each ticket's blocking edges can reference real identifiers. Use the platform's native blocking relationship where it has one; otherwise set each ticket's "Blocked by" to the blocking issues. If the source was an existing issue, make each ticket its sub-issue (tracker doc's operation). Apply the `ready-for-agent` triage label unless instructed otherwise; the tickets are agent-grabbable by construction.

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom.

Do NOT close or modify any parent issue.

<local-ticket-template>

# <NN>: <Ticket title>

**What to build:** the end-to-end behaviour this ticket makes work, from the user's perspective, not a layer-by-layer implementation list.

**Blocked by:** the numbers/titles of the tickets that gate this one, or "None (can start immediately)".

**Status:** ready-for-agent

- [ ] Acceptance criterion 1
- [ ] Acceptance criterion 2

</local-ticket-template>

<story-ticket-template>

Label: ready-for-agent
Blocked by: NN, NN (omit the line when the ticket has no blockers)

# <NN>: <Ticket title>

## What to build

The end-to-end behaviour this ticket makes work, from the user's perspective.

## Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2

</story-ticket-template>

<issue-template>

## Parent

A reference to the parent issue on the tracker (if the source was an existing issue, otherwise omit this section).

## What to build

The end-to-end behaviour this ticket makes work, from the user's perspective, not layer-by-layer implementation.

## Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2

## Blocked by

- A reference to each blocking ticket, or "None (can start immediately)". Omit this section when blockers were set as native edges.

</issue-template>

In every form, avoid specific file paths or code snippets: they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.

## Requires / Next

Requires: the story's `spec.md`, from `/to-spec`. Next: `/review-story`, for a `.stories/` story only. A breakdown outside `.stories/` ends with no offer and no `Next:` line.

After publishing a story's tickets, end with "**The tickets are published.** Next would be a review: a) `/review-story <story> auto 3` (reviews and fixes the findings for up to 3 rounds, committing as it goes, and asks you only about what needs a human), or b) `/review-story <story>` (one review pass). Which one, or none?" "a" or a plain yes runs a), "b" runs b), in this session as the user's explicit invocation; anything else ends the run. Invoked by another skill (its prompt names the caller, such as `deliver`), end with only `Next: /review-story`.
