---
name: to-spec
description: "Turn the current conversation into a spec and publish it to the project issue tracker: no interview, just synthesis of what you've already discussed. Use only when the user, or an agent acting on the user's explicit request, asks to turn the conversation into a spec or to write the story spec; never start it unasked, for example at the end of a grilling."
---

This skill takes the current conversation context and codebase understanding and produces a spec. Do NOT interview the user; just synthesize what you already know.

In this repo the issue tracker is `docs/agents/issue-tracker.md` and the triage label vocabulary is `docs/agents/triage-labels.md`. Read both.

## Process

0. **Uncertainty gate.** When spec'ing a `.stories/` story, list the uncertainty tickets still open: files directly in its `issues/` (not `issues/done/`) whose header block carries a `Type:` line. If any exist, stop: name each one and point to `/de-risk`. Do not write the spec until none remain. An uncertainty the user drops instead counts once its ticket carries an `## Answer` saying it is Out, a `wontfix` label, and sits in `issues/done/`. This gate has no other override.

1. Explore the repo to understand the current state of the codebase, if you haven't already. Use the project's domain glossary vocabulary throughout the spec, and respect any ADRs in the area you're touching. Also read `SECURITY_RULES.md` at the repo root when it exists. Where a decision touches one of its rules, cite the rule by number in that decision (for example "rule 12"), or by its heading where the file does not number its rules, without restating its text; the spec names only the rules its decisions touch, and says nothing about the file when no rule is touched or the file is missing.

2. Sketch out the seams at which you're going to test the feature. Existing seams should be preferred to new ones. Use the highest seam possible. If new seams are needed, propose them at the highest point you can. The fewer seams across the codebase, the better - the ideal number is one.

Check with the user that these seams match their expectations.

3. Write the spec using the template below, then publish it to the project issue tracker. Apply the `ready-for-agent` triage label - no need for additional triage.

When spec'ing a `.stories/` story, read the `## Answer` of every closed uncertainty ticket (a `Type:`-carrying file in `issues/done/`) and carry each `Frame impact:` line into the spec's Further Notes, naming its ticket.

<spec-template>

## Problem Statement

The problem that the user is facing, from the user's perspective.

## Solution

The solution to the problem, from the user's perspective.

## User Stories

A LONG, numbered list of user stories. Each user story should be in the format of:

1. As an <actor>, I want a <feature>, so that <benefit>

<user-story-example>
1. As a mobile bank customer, I want to see balance on my accounts, so that I can make better informed decisions about my spending
</user-story-example>

This list of user stories should be extremely extensive and cover all aspects of the feature.

## Implementation Decisions

A list of implementation decisions that were made. This can include:

- The modules that will be built/modified
- The interfaces of those modules that will be modified
- Technical clarifications from the developer
- Architectural decisions
- Schema changes
- API contracts
- Specific interactions

Do NOT include specific file paths or code snippets. They may end up being outdated very quickly.

Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it within the relevant decision and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.

## Testing Decisions

A list of testing decisions that were made. Include:

- A description of what makes a good test (only test external behavior, not implementation details)
- Which modules will be tested
- Prior art for the tests (i.e. similar types of tests in the codebase)

## Out of Scope

A description of the things that are out of scope for this spec.

## Further Notes

Any further notes about the feature.

</spec-template>

## Requires / Next

Requires: no open uncertainty ticket (step 0's gate). Next: `/to-tickets`.

End with "**`to-spec` is done.** Next would be `/to-tickets <spec path>` (break
the spec into tickets). Shall we continue with it now?" A yes runs it in
this session as the user's explicit invocation; anything else ends the run.
Invoked by another skill (its prompt names the caller, such as `deliver`),
end with only `Next: /to-tickets`.
