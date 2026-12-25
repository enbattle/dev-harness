# 0012. The harness reviews itself

Status: Accepted (2026-12-24)

## Context
The harness grows faster than a person can reread it, and a change to one idea ripples into others.

## Decision
Every documented behavior is mapped in `tests/claims` to the fixtures that prove it, with a phrase that must still appear in the doc. `tests/consistency.sh` checks the claims, that every known limit has a fixture, that config keys agree, and that ADRs are complete, indexed and name at least one enforcer. Decisions live in `docs/adr/`, changes in `CHANGELOG.md`, the map of the code in `docs/architecture.md`. Each change also gets a review by a fresh-context agent that treats the docs as claims to verify.

## Alternatives considered
- Human reads everything: does not scale.
- Agent review only: not deterministic, so it cannot be the gate.

## Invariants
- A doc edit that drops a claimed phrase fails until the claim is updated.
- A fixture nobody cites fails.
- A decision change adds or supersedes an ADR (unenforced: review).

## Enforced by
- `tests/consistency.sh`, run from `verify.test`, and `tests/consistency-mutations.sh`, which proves it catches each kind of drift.
- unenforced: the fresh-context audit and the changelog line per change are review practice until the review skill (phase 5).
