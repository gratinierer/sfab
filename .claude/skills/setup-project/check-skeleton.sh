#!/usr/bin/env bash
# The repo's one check command: what CI and a deploy should both pass.
# The review skills (/review-story auto, /review-code auto, and the
# address-* skills) run it before and after they change code.
#
# This is an unfilled skeleton. It runs nothing yet and exits 0.
# Agents: if you know how this repo is built and tested, fill it in. Add the
# steps in the order CI runs them (generate, build, lint, audit, test), keep
# `set -euo pipefail` so it stops at the first failure, and tell the user what
# you added.
# Keep it quiet: print nothing on success, and only the failing step's output
# on failure, so agents running it don't flood their context window.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "check: scripts/check is an unfilled skeleton, nothing was checked" >&2
