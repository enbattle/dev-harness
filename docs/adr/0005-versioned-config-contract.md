# 0005. A strict, versioned config contract

Status: Accepted (2026-12-24)

## Context
Every project configures the harness in `.harness/config.yml`. A typo that is silently ignored turns a check off without anyone noticing.

## Decision
The config is a strict YAML subset parsed by `core/lib/config.awk`. It requires `version: 1`. Unknown keys, a list where a value belongs (or the reverse), flow syntax, anchors and block scalars fail with exit 2. Duplicate keys fail, since the last one would silently win. A comment may follow a quoted value. A check whose `mode` is left out is on, so a short config never turns a check off by omission. `spec/config.schema.json` is the contract and `spec/config.example.yml` the default.

## Alternatives considered
- Full YAML: needs a parser the core cannot ship (ADR 0002).
- Ignore unknown keys: a misspelled key disables a check.

## Invariants
- The keys in `KNOWN_KEYS`, the schema and the example config are the same set.
- A breaking change to the contract bumps `version` (unenforced: review).

## Enforced by
- `tests/fixtures/config-flow`, `config-unknown-key`, `config-list-shape`, `config-duplicate-key`, `config-quoted-comment`, `config-defaults`.
- `tests/consistency.sh` compares the three key sets.
