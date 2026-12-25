# Philosophy

## The pyramid
Every mistake an agent makes gets caught somewhere. The higher it is caught, the cheaper it is.

| Layer | Catches the mistake by | Cost |
|---|---|---|
| 1. Codebase | API design, types and schemas that make the bad state unrepresentable | Near zero |
| 2. Static analysis | Lint rules, type checks, tests, CI | Seconds |
| 3. Verification | Running the app and checking what it does | Minutes |
| 4. Prose | `AGENTS.md`, skills, docs | Ignored as often as obeyed |
| 5. Human review | A person reading the diff | The most expensive |

When a mistake happens, ask in order and stop at the first yes:
1. Can the code change so this mistake cannot be written?
2. Can a lint rule, type, test or CI check catch it?
3. Can a check that runs the app catch it?
4. Only then: add a line of prose.

A rule in prose works only if the model remembers it. A failing check blocks every time.

## Prose may instruct, never excuse
Agents write a comment that justifies a quick fix instead of fixing it. The comment stays forever, nobody checks it, and the next agent copies the fix. So:
- New code comments fail, except license headers, tool directives, doc comments, and `EXTERNAL: <url>` notes about constraints we cannot change. Doc comments are meant for public APIs; the review skill (phase 5) will hold them to that.
- Markers such as `TODO` or `for now` must cite a tracked ID. Untracked debt becomes permanent.
- New markdown files fail outside allowed paths. Notes, plans and summaries do not belong in the repo.
- Agent instruction files stay short, and every backticked path they mention must exist.

## Enforcement lives outside the agent
The gate is `harness verify`, run by git hooks and CI. It works the same for every agent and every person. Agent-specific hooks only make failures show up sooner. A cloud agent started by a bot may never install the git hook, so CI is the gate that always runs.

## Autonomy is bounded by the checks
Agents get as much autonomy as the checks can verify, and no more. The cheapest way to pass a gate is to weaken it, so the checks themselves must be protected: changes to harness config, lint and type configs, or removed tests need a tracked ID and a human reviewer (phase 2). A rule that only says "do not weaken the checks" is prose, and prose may not excuse.

## Everything an agent needs is in the repo
Skills, agent hooks and rules are committed to the project, not installed per user (skills and hooks arrive in phase 3). Any agent that checks out the repo, including one started by a bot, works to the same standard.

## Core, engine, catalog
dev-harness is generic in how it works and specific in what it produces. Phase 1 built the core; the engine starts in phase 3 and the catalog in phase 4. Depth comes from the engine and the catalog, not from rules that are on by default.
- Core: the gate, the config contract and the prose checks. Only what is true for every codebase. Installed everywhere and kept small.
- Engine: skills copied into each project (init, correct, verify-app, review). They build that project's own checks. Projects may edit their copies, and updates never overwrite those edits.
- Catalog: opt-in entries for mistakes that have actually happened. Each entry gives the symptom and why agents do it, how to detect it, the fix at each pyramid layer, an implementation for each stack, a bad/good fixture pair, and where it came from. Nothing in it runs or loads until a project adopts it. The correct skill checks the catalog before it writes a rule from scratch.

The gate never writes ADRs, PRDs or requirements and never depends on a skill. The engine may include small planning skills, whose output is shaped so the gate can check it: an ADR names the check that enforces it, and each acceptance criterion in a PRD has an ID. Either way the harness holds the code to them: each checkable decision in an ADR becomes a rule, and each acceptance criterion in a PRD becomes a test or verification scenario. A decision that exists only as prose is the weakest layer of the pyramid.

A factory that schedules and runs agents sits above the harness. The harness makes each change trustworthy, whoever or whatever produced it.

## Use existing tools for architecture rules
Rules like "the renderer must not import main-process modules" belong in a dependency-graph tool the stack already has. The harness runs those tools from `verify.lint` today; deciding when to add a rule is the correct skill's job (phase 4). It does not reimplement them.

## Human review is earned down, not skipped
Human review covers what the harness cannot yet prove: infrastructure, data and core user-facing changes, declared as paths (phase 5). Everything else stays reviewed until the ledger shows the harness catches what review used to.

## Bottom-up, not top-down
Write checks for mistakes that actually happened, not ones you imagine. A mistake class earns a check once it happens twice. The generic defaults here are the few failures seen in almost every AI-written codebase.

Each project grows its own checks. A lesson leaves a project at one of two bars:
- Into the catalog: the mistake happened at least once, with evidence and a bad/good fixture pair. Entries are opt-in, so a weak one costs nothing.
- Into the core defaults: the same mistake shows up in many projects, the check is cheap, and it almost never fires falsely. Defaults run everywhere, so a wrong one hurts every project.

Seed the catalog from real failures, never from imagined ones.

## A complete harness, grown one gap at a time
dev-harness aims to be a complete personal harness, so no other skill pack is needed. It gets there bottom-up: a skill or playbook is written once its gap has been felt twice, not copied in bulk. Other packs are inspiration, rewritten in our own words and shaped to feed the gate.

## The harness holds itself to the pyramid
dev-harness keeps itself honest the same way it keeps a project honest (ADR 0012):
1. Make drift impossible where it can: one strict config contract, with the keys in the CLI, schema and example forced to agree.
2. Catch the rest with checks: every documented behavior is tied to fixtures in `tests/claims`, and the consistency test fails when a doc, fixture or ADR falls out of step.
3. Prove the checks work: the mutation test breaks a copy of the repo in each way the consistency test must catch.
4. Prose only for what checks cannot hold: ADR context and the changelog.

Human review sits at the top and is earned down here too. A person reads the summary layer: new or changed ADRs, where the judgment is; the changelog lines; the fresh-context audit report; and `docs/architecture.md` when they need the whole picture again. They read code only where the audit or a decision points them.

The summary layer is trusted because checks back it, not because someone wrote it carefully. When an audit finds the summary misled a reader, that is a mistake class like any other, and it earns a check.

## Ratchet, do not cliff
Checks apply to changed lines, so a legacy codebase can adopt the harness without fixing everything first. The bar rises with every change and never drops.
