# Stories start frame-first

Status: accepted

## Decision

- A new story starts with `story.md`: an `Authored:` line, the `## Frame` and its `## Clarifications`. It is written
  by `/start-story` and `/frame`, never by hand-scaffolding a `spec.md`.
- Every uncertainty the frame lists becomes a `Type:`-carrying ticket and is retired by an artifact (`/de-risk`) before
  `spec.md` is written; `spec.md` is written last and cites them.
- `story.md` and the run logs (`delivery.md`, `implementation.md`, `code-review.md`) never make a story review stale.
- `/start-story` is a door only the user opens; an agent asks the user to run it. A typed `/deliver` counts as the
  user's invocation of every phase skill it drives, and answers none of their gates.
- Stories that already exist keep their layout; none is migrated by rule.

## Context

Stories used to be seeded as `spec.md` plus a `## Clarifications` section, so the spec mixed early guesses with
settled decisions and every early edit made its review stale. Framing first keeps the churn in a file the review
gate ignores, and leaves `spec.md` to decisions that were settled from evidence.

## Considered Options

- **Keep the `spec.md`-first layout** and adapt `/deliver`, `/start-story` and the review skills to it. Rejected:
  every change to those skills would need a second, diverging version.
- **Migrate the open stories** to the new layout. Rejected for now: the owner moves them by hand.

## Consequences

- The story layout, the staleness test and the `/start-story` flow are defined in `docs/agents/issue-tracker.md`.
- Open stories without a `story.md` aren't framed in the new sense; the skills expect the owner to bring them over.
