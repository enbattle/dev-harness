# 0006. Checks are bottom-up, with two promotion bars

Status: Accepted (2026-12-24)

## Context
Rules imagined in advance mostly fire on problems a project does not have. Each project fails in its own way.

## Decision
A mistake class earns a check once it happens twice in a project. A lesson leaves a project at one of two bars: into the catalog once it has happened, with evidence and a bad/good fixture pair; into the core defaults only when many projects show it, the check is cheap and it almost never fires falsely.

## Alternatives considered
- A broad generic rule set: wide, shallow and noisy.
- One bar (two or more projects): blocks useful, opt-in lessons from being shared.

## Invariants
- Core defaults stay few.
- Catalog entries are opt-in and carry fixtures and provenance.
- No catalog entry is written from imagination.

## Enforced by
- unenforced: the ledger and `harness selftest` arrive in phase 4.
