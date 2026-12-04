# Minimal change

The **smallest complete change** is the baseline for every change an agent writes or reviews. It is skill-owned and applies in every repo, whatever its `CODING_STANDARDS.md` says; the repo file only adds to it. A documented repo standard overrides a rule here where it speaks to the same thing.

Rules paraphrased from the ponytail skill (https://github.com/DietrichGebert/ponytail, `skills/ponytail/SKILL.md`, MIT); only its content is adopted, not its session mode, persona or levels.

## Reuse hierarchy

Take the first step that works:

1. Does it need to exist at all? If not, write nothing.
2. An existing helper or pattern in this codebase.
3. A standard-library or platform feature.
4. A dependency that is already installed.
5. One line a reader gets at a glance.
6. The minimum code that works.

## Rules

- No speculative abstraction, wrapper, option, config or "for later" code. Build for the requirement in hand.
- Deleting beats adding. Remove code the change makes dead.
- Keep the structure the codebase already has: its layout, naming and patterns.
- Before a bug fix, grep every caller of the touched function, and fix the root cause once in shared code instead of patching each call site.
- Moved or merged code keeps its error handling and validation.
- A shortcut with a known limit carries a comment: `shortcut: <the limit>, <when to upgrade>`.
- Never cut validation, error handling that prevents data loss, or security.

Testing is not covered here: `/tdd` is the test discipline.
