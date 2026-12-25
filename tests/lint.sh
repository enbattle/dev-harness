#!/bin/sh
set -u

cd "$(dirname "$0")/.." || exit 2
set -- core/bin/harness adapters/git/pre-commit adapters/ci/verify.sh tests/run.sh tests/lint.sh tests/consistency.sh tests/consistency-mutations.sh

status=0
for f in "$@"; do
	sh -n "$f" || status=1
done
for f in core/lib/*.awk; do
	awk -f "$f" /dev/null >/dev/null || status=1
done

if ! command -v shellcheck >/dev/null 2>&1; then
	echo "lint: shellcheck is not installed (macOS: brew install shellcheck; Debian/Ubuntu: apt-get install shellcheck)" >&2
	exit 1
fi
shellcheck -s sh "$@" || status=1
exit "$status"
