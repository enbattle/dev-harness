# dev-harness agent guide

`PHILOSOPHY.md` is the design brief. Read it before changing behavior.

## Verify before you report done
- Run `core/bin/harness verify` and fix every failure. Never skip, weaken or suppress a check to get green.
- The verify commands live in `.harness/config.yml`.

## Working on this repo
- Shell is POSIX `sh` and awk is POSIX awk. Both must run on macOS (BSD awk) and Linux (mawk, gawk).
- Pass multi-line values to awk through `ENVIRON`, never `-v`: BSD awk rejects newlines in `-v`.
- No code comments. Names and small functions carry the meaning.
- Every check has fixtures in `tests/fixtures/`: one case where it fails and one where it passes.
- A failure message names the fix, not just the rule.
- A behavior change updates its line in `tests/claims`; `tests/consistency.sh` fails otherwise.
- A decision change adds an ADR in `docs/adr/` or supersedes one. Every change adds a line to `CHANGELOG.md`.
- `docs/architecture.md` maps the code.

## When something goes wrong
Fix the harness before the prose: make the mistake impossible, then catch it with a check, then a test. A new line here is the last resort.
