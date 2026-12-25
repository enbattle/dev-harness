# 0001. Enforcement lives outside the agent

Status: Accepted (2026-12-24)

## Context
Rules in `AGENTS.md` or a skill work only when the model remembers them. Agents differ (Claude Code, Cursor, Codex, people), and a cloud agent started by a bot may never load local hooks or plugins.

## Decision
The gate is one command, `harness verify`. A git pre-commit hook runs it on staged changes, and CI runs it on every push and PR. Agent-specific hooks are optional and only surface failures sooner. `harness init --hook` writes a pre-commit hook that calls the harness by absolute path; `adapters/git/pre-commit` is the same one line for projects that use a hook manager. In CI, a PR is checked against its base branch and a push against its `before` commit. When a push has no usable `before` commit, it checks the last commit (`HEAD~1..HEAD`); a root commit is checked in full, against the empty tree, in SHA-1 and SHA-256 repositories alike. A shallow clone fails, since it cannot be compared. Verify commands run without git's `GIT_INDEX_FILE`, so a test that uses git cannot write into the commit being made.

## Alternatives considered
- Agent-specific integrations: each agent needs its own, and none of them binds the others.
- Prose rules only: ignored as often as obeyed.

## Invariants
- The gate never depends on a particular agent, plugin or skill being installed.
- CI is the gate that always runs; the git hook is a convenience.
- A CI run never passes without checking something it could have checked.
- `harness verify` exits 0 on pass, 1 on a failed check, 2 on a usage or config error.

## Enforced by
- `tests/fixtures/init-and-hook` (a real `git commit` is blocked by the hook).
- `tests/fixtures/ci-fallback`, `ci-shallow`, `ci-root`, `hook-index`.
- `.github/workflows/harness.yml` and `adapters/ci/github-actions.yml` (first CI run pending).
