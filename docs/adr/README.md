# Architecture decision records

One file per decision. A new decision that changes an old one says `Supersedes NNNN`, and the old one's status becomes `Superseded by NNNN`. Copy `TEMPLATE.md` to start one.

- [0001. Enforcement lives outside the agent](0001-enforcement-outside-the-agent.md)
- [0002. POSIX sh and awk, no language runtime](0002-posix-sh-and-awk.md)
- [0003. Prose may instruct, never excuse](0003-prose-may-instruct-never-excuse.md)
- [0004. Checks apply to changed lines only](0004-diff-scoped-ratchet.md)
- [0005. A strict, versioned config contract](0005-versioned-config-contract.md)
- [0006. Checks are bottom-up, with two promotion bars](0006-bottom-up-checks-and-two-bars.md)
- [0007. Core, engine, catalog](0007-core-engine-catalog.md)
- [0008. Architecture rules go to existing tools](0008-existing-tools-for-architecture.md)
- [0009. The harness holds code to ADRs and PRDs; a factory sits above it](0009-harness-scope-and-planning.md)
- [0010. Autonomy is bounded by the checks, and the checks are protected](0010-autonomy-bounded-by-checks.md)
- [0011. A complete personal harness, grown one gap at a time](0011-own-complete-harness.md)
- [0012. The harness reviews itself](0012-self-review.md)
