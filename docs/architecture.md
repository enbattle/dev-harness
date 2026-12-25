# Architecture

A one-page map of the harness. Why each part exists is in `docs/adr/`.

## Flow of `harness verify`
1. `core/bin/harness` finds the repo root and reads `.harness/config.yml` through `core/lib/config.awk`. That turns the strict YAML subset into `key=value` lines (`a.b[]=item` for lists). Unknown keys, bad enums and a missing `version: 1` stop the run with exit 2 (ADR 0005).
2. It picks the scope: the working tree against `HEAD` plus untracked files (default), `--staged`, or `--base <ref>` from the merge-base. It builds one `git diff -U0` of added lines and a list of new files (ADR 0004). The awk checks skip `.harness/` and the `exclude` prefixes.
3. Prose checks, all reading that diff and passing config to awk through `ENVIRON` (ADR 0002):
   - `core/lib/scan.awk` finds comments per language class (hash, slash, dash, by extension or shebang), groups them into units, drops allowed ones and reports `comment` and `marker` findings.
   - `core/lib/markdown.awk` reports new markdown files outside `prose.new_markdown.allow`.
   - `check_agents` in `core/bin/harness` counts lines in each agent file and runs `core/lib/refs.awk` to check every path it mentions.
4. `core/lib/report.awk` prints every finding and a "How to fix" section.
5. The `verify` commands run in order (`typecheck`, `lint`, `test`, `run`) through `sh -c`, stopping at the first failure.
6. Exit 0 on pass, 1 on any failure, 2 on a usage or config error.

## Other entry points
- `harness init [--hook]` copies `spec/config.example.yml`, `templates/AGENTS.md` and `templates/CLAUDE.md` without overwriting, and with `--hook` writes a pre-commit hook.
- `adapters/git/pre-commit` runs `harness verify --staged` for projects that use a hook manager; `init --hook` writes its own copy with an absolute path.
- `adapters/ci/verify.sh` picks the base for CI: the PR base branch, else the pushed range, else the last commit, else (root commit) commands only.

## Files
| Path | Role |
|---|---|
| `core/bin/harness` | CLI, config loading, scopes, agents check, verify commands |
| `core/lib/*.awk` | Config parser, comment and marker scanner, markdown check, ref extractor, report |
| `spec/` | Config contract (`config.schema.json`) and default config |
| `templates/` | Agent instruction files that `init` installs |
| `adapters/` | Git hook and CI glue |
| `tests/run.sh` | Fixture runner: each case is a temp git repo with a base, a change and an `expect` file |
| `tests/claims` | Each documented behavior, the doc phrase that states it, and the fixtures that prove it |
| `tests/consistency.sh` | Checks claims, known limits, config keys and ADRs agree |
| `tests/consistency-mutations.sh` | Breaks a copy of the repo in each way `consistency.sh` must catch, and fails if one slips through |
| `docs/adr/` | Design decisions with their invariants and what enforces them |

## Adding or changing a check
1. Write the failing and passing fixtures in `tests/fixtures/`.
2. Change the code until they pass.
3. Update the doc that states the behavior, and its line in `tests/claims`.
4. If a decision changed, add an ADR or supersede the old one.
5. Add a line to `CHANGELOG.md`.
