# 0010. Autonomy is bounded by the checks, and the checks are protected

Status: Accepted (2026-12-24)

## Context
An agent can get green by weakening the gate: editing the config, loosening a lint config, adding to an allow regex or deleting a test. Human review is the most expensive layer and should shrink only when the harness proves it can.

## Decision
Agents get as much autonomy as the checks can verify. Changes to harness config, lint and type configs, or removed tests will fail without a tracked ID and go to a human reviewer. Human review covers declared high-risk paths and narrows only as the escape rate allows.

## Alternatives considered
- Rely on the prose rule "do not weaken the checks": that is prose excusing nothing, and nothing enforces it.
- Remove human review now: nothing yet measures what it would miss.

## Invariants
- From phase 2, changing a check's config, lint config or tests is never a silent way to get green.
- Until phase 2 the gate does not protect itself; README Known limits says so.

## Enforced by
- `tests/fixtures/limit-config-unprotected` pins today's gap.
- unenforced: protected checks arrive in phase 2, `review.human_required` and the escape rate in phases 4 and 5.
