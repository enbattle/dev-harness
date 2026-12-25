# 0011. A complete personal harness, grown one gap at a time

Status: Accepted (2026-12-24)

## Context
pstack and Matt Pocock's skills are good, but they are shaped for their authors, and their output does not feed this gate.

## Decision
dev-harness aims to be a complete personal harness, so no other pack is needed. A skill or playbook is written once its gap has been felt twice. Other packs are inspiration: ideas rewritten in our own words, credited in the README, with no copied text.

## Alternatives considered
- Install both packs: their output does not know the gate exists.
- Rewrite every skill up front: top-down, the mistake ADR 0006 rejects.

## Invariants
- No file copies text from another pack; copying would require its MIT notice.

## Enforced by
- unenforced: a judgment call checked in review.
