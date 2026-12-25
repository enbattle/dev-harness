# Changelog

## Unreleased
- CI and the CI template use `actions/checkout@v5`, which runs on Node.js 24.
- First CI run: fixtures inherited CI's relative `HARNESS` path and their hooks failed. `tests/run.sh` now clears harness and CI variables, and each OS in the CI matrix reports on its own.
- Fixes from the third code review:
  - `global` and `eslint-env` count as directives only in JavaScript block comments, and editor mode lines only on line 1 or 2.
  - After a directive, words count as rule names only if they look like one. `upstream:` and `API BUG` are prose.
  - An `EXTERNAL:` note covers only its own line. License headers still cover their block.
  - Untracked names starting with `-`, CRLF endings and `diff.interHunkContext` no longer hide or misplace findings.
  - `--staged` checks agent-file references against the index. `.md` and `Node.js` in backticks are not paths.
  - SHA-256 repositories work before their first commit and in CI. A `--config` file is not scanned as a change.
  - Known limit: rule names with no dash, digit or slash after a directive.
- Fixes from the second code review:
  - A tracked ID on one comment line no longer excuses prose on the next.
  - Every comment on a line is checked, including after a block comment or directive. Prose after a directive must cite a tracked ID.
  - Shell: `;#` starts a comment and backslashes do not escape inside single quotes. Rust char literals such as `'"'` are read correctly.
  - File names that git quotes (`"`, `\`, tab) are checked. A name with a newline is skipped with a message.
  - Agents check: `@` imports resolve relative to their own file, a backticked command's first word is checked even without a slash, and `--staged` reads the staged version.
  - CI: a root commit is checked in full. The template can pin `HARNESS_REF` to a commit SHA. The repo's workflow runs with read-only permissions.
  - Known limit: SQL, Lua and Haskell block comments.
- Fixes from the first code review:
  - A tracked ID excuses only its own line. `EXTERNAL:` notes and license headers count only at the start of a comment.
  - Directives must match their tool's syntax (`// pragma: skipping auth` is a comment), and prose inside a multi-line directive block is checked.
  - A check whose `mode` is left out is on. With markers off, a tracked-debt comment is still allowed.
  - Untracked files without a final newline, and paths with spaces, no longer hide comments.
  - The agents check skips slash names with no extension (`origin/main`) and expands `@~/` imports.
  - `--config` is read relative to the current directory. Verify commands no longer inherit git's `GIT_INDEX_FILE` from a hook.
  - The CI template runs with read-only permissions.
- PHILOSOPHY: "The harness holds itself to the pyramid", saying what a human reads to review a change and why that is enough. `tests/claims` can now cite test scripts as well as fixtures.
- Fixes from the first fresh-context audit:
  - Tool directives no longer hide marker words, and directive matching needs a real directive (`// go: away` is a comment).
  - A tracked ID counts only as a whole token (`BATCH-5` no longer satisfies `H-[0-9]+`).
  - Config: duplicate keys fail, a comment may follow a quoted value, and a list given as a value (or the reverse) gets its own message.
  - The agents check also checks the first word of a backticked command.
  - The CI adapter checks the last commit when a push has no usable `before` commit, instead of skipping prose checks, and fails on a shallow clone. "Nothing was checked" is now reported honestly.
  - Docs: the diff-only scope and the agents-check exception are stated precisely, planned features carry their phase, three more known limits are pinned by fixtures, and every ADR must name an enforcer.
  - CI runs the tests under mawk and gawk on Linux.
- Self-review: `tests/claims` and `tests/consistency.sh`, ADRs 0001 to 0012 in `docs/adr/`, `docs/architecture.md`, and fixtures that pin each known limit.

## Phase 1
- `harness verify` gate with comment, marker, markdown and agents checks on changed lines, and verify commands.
- `harness init [--hook]`, git pre-commit adapter, CI adapter and GitHub Actions workflow.
- Strict, versioned config contract in `spec/`.
