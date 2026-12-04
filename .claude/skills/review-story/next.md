# review-story: next step

Read by `SKILL.md`, "Requires / Next", at the end of a standalone run.

After the commit (a single pass) or the final report (`auto`) of a
standalone run, end with the first offer that applies:

- any `open` row: `/address-story-review-findings`. End with "**The review
  is done.** Next would be addressing the open findings: a)
  `/address-story-review-findings <story> auto` (works through them
  unattended, committing per finding, and leaves open what needs you), or
  b) `/address-story-review-findings <story>` (walks them with you one at a
  time). Which one, or none?" "a" or a plain yes runs a), "b" runs b).
- else, when the story has no tickets yet (`SKILL.md` step 0, "No tickets yet"), with
  or without a spec: end with "**`review-story` is done.** Next would be `/to-tickets
  .stories/<story>/spec.md` (break the reviewed spec into tickets). Shall we
  continue with it now?"
- else: end with "**`review-story` is done.** Next would be
  `/implement-story <story>` (the review is clean). Shall we continue with
  it now?"

The chosen step runs in this session as the user's explicit invocation;
anything else ends the run.
