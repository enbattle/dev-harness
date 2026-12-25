# 0002. POSIX sh and awk, no language runtime

Status: Accepted (2026-12-24)

## Context
The harness must run in any project, whatever its stack, without asking it to install Node, Python or Go.

## Decision
The core is POSIX `sh` plus POSIX `awk`, and nothing else beyond `git`. It must run on macOS (BSD awk) and Linux (mawk, gawk). Multi-line values go to awk through `ENVIRON`, because BSD awk rejects newlines in `-v`.

## Alternatives considered
- Node or Python: richer parsing, but every project would need the runtime.
- A compiled binary: fast, but needs a release pipeline per platform before phase 1 is useful.

## Invariants
- `core/` uses POSIX utilities plus `git`, `mktemp`, `readlink` and `grep -I`. These four are not in POSIX but ship on macOS and every mainstream Linux.
- awk programs avoid gawk-only features.
- Config values reach awk through `ENVIRON`, never `-v`.

## Enforced by
- `tests/lint.sh` (`sh -n`, awk syntax, `shellcheck -s sh`).
- The CI matrix runs the tests on macOS (BSD awk) and on Ubuntu under both mawk and gawk (first CI run pending).
- unenforced: no check flags a new non-POSIX utility; review catches it.
- `tests/fixtures/config-unknown-key` failed silently under BSD awk before the `ENVIRON` fix.
