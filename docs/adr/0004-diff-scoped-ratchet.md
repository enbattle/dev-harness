# 0004. Checks apply to changed lines only

Status: Accepted (2026-12-24)

## Context
A legacy codebase cannot adopt a gate that fails on everything already in it.

## Decision
Prose checks read `git diff -U0` for the chosen scope: the working tree against `HEAD` with untracked files, the staged changes, or the changes since the merge-base with a base ref. Existing lines are never checked by the comment, marker and markdown checks. The diff ignores the user's `diff.interHunkContext`, and CRLF line endings are read as LF. The agents check is the exception: it reads each agent file in full, because a short, accurate agent file is a property of the whole file.

## Alternatives considered
- Whole-repo scans with an allow-list: a cliff on day one.
- Whole-file checks on touched files: punishes whoever touches an old file.

## Invariants
- Untouched legacy code never fails the comment, marker or markdown check. A legacy `AGENTS.md` that is too long or cites dead paths fails until fixed.
- The bar can only rise: each change is held to the current rules.
- Baselines and pattern budgets (phase 2) extend this; they never lower it.

## Enforced by
- `tests/fixtures/legacy-untouched`, `base-mode`, `worktree-untracked`.
- Claims C-9 to C-12, P-6.
