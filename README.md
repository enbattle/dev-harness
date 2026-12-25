# dev-harness

A small, agent-neutral enforcement layer for AI-written code. Every agent's mistakes get caught by checks, not by rules in a markdown file. Works with Claude Code, other agents, and people. Works with any language. See `PHILOSOPHY.md` for why.

## Status
Phase 1: the `harness verify` gate, prose checks, git and CI adapters.

| Phase | Adds |
|---|---|
| 1 (built, first CI run pending) | Config contract, `harness verify`, prose checks, git hook, CI workflow |
| 2 | Baseline ratchet for legacy repos, pattern budgets, tracked suppressions. Protected checks: changes to `.harness/`, lint and type configs, or removed tests fail without a tracked ID, and those paths later go into `review.human_required` |
| 3 | `harness-init` skill that detects the stack and any existing boundary tools (dependency-cruiser, import-linter, depguard, ArchUnit). Skills are copied into the project and pinned, with `harness update` to refresh them (it skips or flags files the project has edited, never overwrites them), so cloud agents started by bots get them too. The Stop hook goes in the project's `.claude/settings.json`. A Claude Code plugin is an optional extra for local use. ADR and PRD templates, installed by `harness-init`: an ADR has an "Enforced by" field naming its check (or `unenforced: <reason>`), and each PRD acceptance criterion has an ID. Engine skills grow to include playbooks and small planning skills (TDD, bug fix, feature, PRD, ADR), each added only after its gap has been felt |
| 4 | `harness-correct` skill, ledger, `harness selftest`, health numbers (repeat rate, escape rate, budget trend). `harness-correct` also turns each checkable decision in an ADR into a rule. `harness verify --format json` reports findings, the failed step and each fix as structured output, which the ledger records. Architecture rules such as "X must not import Y" go to existing dependency-graph tools run from `verify.lint`, not to a custom checker. A `catalog/` of opt-in entries for mistakes seen in real projects (symptom, fix at each pyramid layer, implementation for each stack, bad/good fixtures, where it came from). `harness-correct` checks the catalog before writing a new rule, and `harness selftest` runs every entry's fixtures. Seed entries come only from real evidence: timer spread, renderer → main imports, swallowed exceptions, `any` creep, unrequested markdown, a project glossary (adopting it adds the glossary file to the allowed markdown paths), and "source changed without a test change" |
| 5 | Review skill (fresh context; treats any justification in code, docs or PR text as a claim to verify) and app-verification skill, whose scenarios come from PRD acceptance criteria. A PR cites the tracked ID of the requirement it implements. Selective human review: `review.human_required` paths in config, CI reports which high-risk areas a change touches, and CODEOWNERS entries are generated from the same list. Review narrows only once the escape rate shows the harness catches what review used to. The review skill checks that tests assert behavior, not implementation. An opt-in fail-first check: a bug fix's regression test must fail on the base commit and pass on the head commit |

## Quick start
Requirements: POSIX `sh`, `awk` and `git`. No language runtime.

```sh
git clone https://github.com/enbattle/dev-harness ~/.dev-harness
mkdir -p ~/.local/bin && ln -s ~/.dev-harness/core/bin/harness ~/.local/bin/harness
cd your-project
harness init --hook
```

The templates tell agents to run `harness verify`, so `harness` must be on `PATH` (here through `~/.local/bin`).

`init` writes `.harness/config.yml`, `AGENTS.md` and `CLAUDE.md` where they are missing. With `--hook` it also installs a pre-commit hook that runs `harness verify --staged`. Set your project's commands in `.harness/config.yml`:

```yaml
verify:
  typecheck: "npm run typecheck"
  lint: "npm run lint"
  test: "npm test"
```

Then run `harness verify`. For CI, copy `adapters/ci/github-actions.yml` to `.github/workflows/harness.yml`. It installs dev-harness from `main` (`HARNESS_REF`) until the first tagged release; pin `HARNESS_REF` to that tag or a commit SHA once there is one. CI needs full history (`fetch-depth: 0`); on a shallow clone the adapter fails rather than skip checks.

## What `harness verify` checks
The comment, marker and markdown checks run on changed lines only, so existing code in a legacy repo is left alone. The agents check reads each agent file in full on every run.

| Check | Fails when |
|---|---|
| `comment` | A changed line adds a code comment that is not a license header, tool directive, doc comment, `EXTERNAL: <url>` note, or marker with a tracked ID |
| `marker` | A changed line adds a marker word such as `TODO` or `for now` without a tracked ID like `H-12` |
| `markdown` | A new markdown file appears outside the allowed paths |
| `agents` | `AGENTS.md` is too long, or a backticked path in it does not exist (for a backticked command, its first word if that is a path). A name with a slash but no file extension, like `origin/main`, is not treated as a path, nor is an extension or a product name such as `.md` or `Node.js`. `@` imports resolve relative to the file that contains them, and `@~/` imports are read from your home directory. With `--staged` it reads the staged version of each agent file |

Then the `verify` commands run in order: `typecheck`, `lint`, `test`, `run`. The first failure stops the run. Every failure prints how to fix it.

| Option | Scope |
|---|---|
| `harness verify` | Working tree against `HEAD`, including untracked files |
| `harness verify --staged` | Staged changes (the pre-commit hook) |
| `harness verify --base main` | Changes since the merge-base with `main` (CI) |
| `--config <path>` | Use another config file, relative to the current directory. The file itself is not scanned as a change |

## Known limits
- Comment detection reads each changed line with a per-language table (`//`, `#`, `--`, `/* */`). A comment marker inside a regex literal or a multi-line string can be misread.
- Files whose type is not in that table get marker checks only, not comment checks. CSS and HTML comments are not checked yet, nor YAML, TOML, Dockerfile, Makefile, Terraform or Vue.
- SQL `/* */`, Lua `--[[ ]]` and Haskell or Elm `{- -}` block comments are not checked; only `--` line comments are.
- A file whose name contains a newline is skipped, with a message.
- After a directive, a rule name with no dash, digit or slash (ESLint `eqeqeq`, `curly`) reads as prose and is flagged. Cite a tracked ID on that line, or use the rule's options form.
- An apostrophe in JSX text (`<p>Don't</p>`) is read as the start of a string, so a comment after it on the same line is missed.
- A line added inside an existing block comment is not seen as a comment, because the diff does not show the opening `/*`.
- With `--staged`, the verify commands run against the working tree, not the staged snapshot.
- Doc comments (`/**`, `///`, `//!`) are allowed anywhere, not only on public APIs. Set `doc_comments: deny` to close this; the review skill (phase 5) will catch misuse.
- Tracked IDs are checked for format only. Any `H-<number>` passes until the ledger (phase 4) can confirm the ID exists and has not expired.
- `exclude` does not apply to the `agents` check, which always reads the files listed in `prose.agents_md.paths`.
- The gate does not protect itself yet. A change that turns a check off in `.harness/config.yml` passes in the same change. Protected checks arrive in phase 2.

## Influences
Ideas, not code, from [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan and [Matt Pocock's skills](https://github.com/mattpocock/skills).

## Development
`core/bin/harness verify` runs `tests/lint.sh` (needs `shellcheck`), `tests/run.sh`, `tests/consistency.sh` and `tests/consistency-mutations.sh`, which breaks a copy of the repo in each way the consistency test must catch. Every check has fixtures in `tests/fixtures/`. Run one with `sh tests/run.sh <fixture-name>`.

How the harness keeps itself honest:
- `tests/claims` maps every documented behavior to the fixtures that prove it, with a phrase that must stay in the doc. `tests/consistency.sh` fails if a phrase disappears, a fixture is uncited, a known limit has no fixture, the config keys disagree, or an ADR is incomplete.
- `docs/adr/` records each design decision and what enforces it. `docs/architecture.md` maps the code. `CHANGELOG.md` has one line per change.
- To review a change, read its new or changed ADRs, its changelog lines, a fresh-context audit and, for the whole picture, `docs/architecture.md`. Read code only where those point. `PHILOSOPHY.md` explains why this is enough: the summary layer is backed by checks.
