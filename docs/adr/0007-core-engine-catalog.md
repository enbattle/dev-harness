# 0007. Core, engine, catalog

Status: Accepted (2026-12-24)

## Context
A foundation alone is shallow; a generic harness that covers every codebase is wide but shallow too. Deep checks are always specific to one codebase.

## Decision
Three layers. The core (gate, config contract, prose checks) is installed everywhere and kept small. The engine is skills copied into each project that build that project's own checks; projects may edit their copies and updates never overwrite them. The catalog holds opt-in entries for real mistakes, consulted by the correct skill before it writes a rule from scratch.

## Alternatives considered
- Foundation only: every project relearns the same lessons.
- Generic harness: bloat and false positives.

## Invariants
- The gate never depends on a skill.
- Nothing in the catalog runs or loads until a project adopts it.
- `harness update` skips or flags locally edited skill files.

## Enforced by
- unenforced: the engine starts in phase 3 and the catalog in phase 4.
