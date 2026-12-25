# 0008. Architecture rules go to existing tools

Status: Accepted (2026-12-24)

## Context
Rules like "the renderer must not import main-process modules" are the deepest checks a project has. Good dependency-graph tools already exist per stack.

## Decision
The harness runs dependency-cruiser, eslint-plugin-boundaries, import-linter, depguard, ArchUnit or similar from `verify.lint`, and decides when a rule is needed. It does not reimplement them.

## Alternatives considered
- A custom import checker in awk: shallow, and duplicates mature tools.

## Invariants
- The core contains no language-specific import analysis.

## Enforced by
- unenforced: `harness-init` (phase 3) detects these tools and `harness-correct` (phase 4) writes their rules.
