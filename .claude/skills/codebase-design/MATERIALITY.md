# Materiality

A review finding is **material** or **advisory**. The reviewer decides when it creates the finding, with the evidence at hand; no later agent reclassifies it. It is skill-owned and applies in every repo, in `review-story` and `review-code` (the reviewers) and in the `address-*` skills (which present advisories and never create or demote one).

## The cite-or-name test

A finding is **material** iff it does one of these:

- **Cites** the source of truth it violates: the spec line, the issue's acceptance criterion, a documented standard (`CODING_STANDARDS.md`, the baselines), or a security rule.
- **Names** a concrete, demonstrable failure mode: the input, the day or the person it costs, the wrong behaviour it causes.

Everything else is **advisory**: a preference, a nit, a "could be clearer", a risk nobody can describe. An advisory row states, in its description, a one-line `failed test:` reason saying which half it misses, such as `failed test: no cited rule, no failure named`.

## Doubt and the tiebreaker

- Rework impact is the tiebreaker: would this mislead a future implementer, or make the next person redo work? If yes, it is material.
- Genuine doubt after that → advisory.
- **Security floor**: a security-rule violation is never advisory. A Security-axis finding cites its rule or it is not reported; there is no cite-free self-downgrade.

## Zero findings is success

A review that finds nothing material is a full success and says so. Padding a review with marginal findings to justify the run is an anti-pattern: it costs the reader's attention in a table that must stay readable for the life of the story.

## What an advisory is

Recorded, not owed. It is not `open`, so it blocks no gate and ends no loop round; it needs no user say-so (unlike `wontfix`). Only the user promotes an advisory to `open` or demotes an `open` row to `advisory`; no agent demotes an existing `open` row.
