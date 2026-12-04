---
name: start-story
description: Start one story from a bare GitHub issue or a freeform idea.
disable-model-invocation: false
---

# New story

Accept one bare GitHub issue (`#42`, `42` or an issue URL) or one freeform idea as the argument. Start at
most one story per invocation. Read the repository's
`docs/agents/issue-tracker.md`, section "Starting work from a bare GitHub
issue", before doing anything else. That section is the authority for
scaffolding; execute it rather than substituting instructions from this
skill. If it is absent, stop loudly and say the section is missing; do not
attempt to scaffold from memory.

For a **bare issue**, execute that section, beginning with its full-number
existing-folder check. If `.stories/<n>-*/` already exists, stop and
reference the existing story instead of fetching, re-framing or creating
anything. Follow its cross-repo confirmation and slug confirmation as
written. Use the `frame` skill on the scaffolded story for its
draft/correct/grill conversation; preserve the section's stop after
framing.

For a **freeform idea**, use the `frame` skill's draft, correction and
single grill-round method *in the session*, with no files or GitHub writes.
If the idea is epic-sized, give a one-line split notice and let the user
choose one smaller story for this run; do not create multiple stories. Only
once the frame survives its grill round, create the GitHub issue as
`docs/agents/commit-policy.md` describes ("Whenever a new GitHub issue is
created"). Confirm the title-derived folder slug with the
user before creating any directory. With the new issue number, execute the repository's
canonical bare-issue section for scaffolding; its framing step is already
satisfied by the in-session frame, so no second correction/grill round runs.
Once the story exists, use
`frame` to persist the settled frame and clarifications in that existing
story. If issue creation fails, stop without creating a folder.

After framing, hard-stop for the whole run, whichever branch you took: do
not carry out `frame`'s file-each-uncertainty-as-a-ticket step here. Only a
yes to the offer below lifts the stop.

## Requires / Next

Requires: nothing. Next follows the frame's Uncertainties line, not the
tickets that exist:

- **It lists any**: end with "**`start-story` is done.** Next would be
  filing the frame's uncertainties as tickets (each one gets its `de-risk`
  artifact). Shall we continue with it now?" A yes runs `frame`'s filing
  step on this story, then ends with "**The uncertainty tickets are
  filed.** Next would be `/de-risk <story>` (retire them with artifacts).
  Shall we continue with it now?"
- **It lists none**: end with "**`start-story` is done.** Next would be
  `/to-spec <story>` (no uncertainty to retire). Shall we continue with it
  now?"

A yes runs the named step in this session as the user's explicit
invocation; anything else ends the run.

Invoked by another skill (its prompt names the caller, such as `deliver`),
file nothing and make no offer. The entire closing statement is exactly one
line, `Next: /de-risk` when the Uncertainties line lists any, else
`Next: /to-spec`.
