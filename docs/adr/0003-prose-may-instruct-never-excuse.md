# 0003. Prose may instruct, never excuse

Status: Accepted (2026-12-24)

## Context
Agents write a comment that justifies a shortcut instead of fixing it. The comment outlives the reason, nobody checks it, and the next agent copies the shortcut. The same happens with new notes files and untracked `TODO`s.

## Decision
New code comments on changed lines fail, except license headers, tool directives, doc comments, `EXTERNAL: <url>` notes and markers with a tracked ID. Marker words must cite a tracked ID. New markdown files fail outside allowed paths. A tool directive that contains a marker word still needs a tracked ID. A tracked ID counts only as a whole token, so `BATCH-5` does not satisfy `H-[0-9]+`, and it excuses only the line it is on. An `EXTERNAL:` note counts only at the start of a comment line and covers only that line; a longer note repeats `EXTERNAL:`. A license header counts only at the start of a comment and covers its whole block, since license texts run long. `/* global */` and `eslint-env` directives count only as JavaScript block comments listing names, and an editor mode line only on line 1 or 2. Directives match their tool's exact syntax. Text after a directive, and inside a multi-line directive block, must be rule names or cite a tracked ID. Every comment on a line is checked, including one that follows a closed block comment or a directive. Agent instruction files stay short and every backticked path they mention must exist.

## Alternatives considered
- Ban only bad comments by meaning: needs a model, so it cannot be a deterministic gate. The phase 5 review skill adds that layer.
- Warn instead of fail: warnings get ignored.

## Invariants
- Comment, marker and markdown checks only read changed lines or new files.
- Every failure message names the fix.
- Doc comments are allowed anywhere until `doc_comments: deny` or the review skill narrows them.

## Enforced by
- Fixtures cited by claims C-1 to C-5, C-16, C-22 to C-27, C-33, C-34, C-38 and P-1 to P-4 in `tests/claims`.
