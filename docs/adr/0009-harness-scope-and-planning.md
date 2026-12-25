# 0009. The harness holds code to ADRs and PRDs; a factory sits above it

Status: Accepted (2026-12-24)

## Context
Planning skills write PRDs and ADRs, factories schedule many agents, and the harness checks the work. Mixing these jobs makes each worse.

## Decision
The gate never writes ADRs, PRDs or requirements. The engine may include small planning skills whose output the gate can check: an ADR has an "Enforced by" field, and each PRD acceptance criterion has an ID. Checkable ADR decisions become rules; acceptance criteria become tests or scenarios. A factory that schedules agents is a layer above the harness.

## Alternatives considered
- Own the whole planning process: the process-owning framework both reference packs warn against.
- Ignore ADRs and PRDs: decisions stay as prose, the weakest layer.

## Invariants
- Every ADR names what enforces it, or says `unenforced: <reason>`.
- The harness makes a change trustworthy whoever produced it.

## Enforced by
- `tests/consistency.sh` requires an `## Enforced by` section in every ADR here.
- unenforced elsewhere: ADR and PRD templates arrive in phase 3, ADR-to-rule in phase 4, PRD scenarios in phase 5.
