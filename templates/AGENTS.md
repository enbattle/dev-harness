# Agent guide

## Verify before you report done
- Run `harness verify` and fix every failure. Never skip, weaken or suppress a check to get green.
- The project's verify commands live in `.harness/config.yml`, not here.

## When something goes wrong, fix the harness, not just the code
Ask in order and stop at the first yes:
1. Can the code change so this mistake cannot be written? (types, schemas, API shape)
2. Can a lint rule, type, test or CI check catch it?
3. Can a check that runs the app catch it?
4. Only then add a line to this file.

## Prose may instruct, never excuse
- Do not add code comments. Make the code say it: names, types, tests.
- Allowed: license headers, tool directives, public API docs, and `EXTERNAL: <url>` for constraints we cannot change.
- Do not create markdown files nobody asked for (notes, plans, summaries).
- A marker such as `TODO`, `HACK` or `for now` must cite a tracked ID, like `TODO(H-12)`. Better: fix it now.
