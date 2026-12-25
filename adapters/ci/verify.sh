#!/bin/sh
set -u

h=${HARNESS:-harness}

if [ -n "${GITHUB_BASE_REF:-}" ]; then
	exec "$h" verify --base "origin/$GITHUB_BASE_REF"
fi

before=${HARNESS_BEFORE:-}
case $before in
	'' | 0000000000000000000000000000000000000000) ;;
	*)
		if git cat-file -e "$before^{commit}" 2>/dev/null; then
			exec "$h" verify --base "$before"
		fi
		;;
esac

if [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" = true ]; then
	echo "harness: shallow clone, so there is no base to compare against. Fetch full history (GitHub Actions: actions/checkout with fetch-depth: 0)." >&2
	exit 2
fi

if git rev-parse -q --verify HEAD~1 >/dev/null; then
	echo "harness: push has no usable 'before' commit; checking the last commit only (HEAD~1..HEAD)" >&2
	exec "$h" verify --base HEAD~1
fi

echo "harness: root commit; checking all of it" >&2
exec "$h" verify --base "$(git hash-object -t tree /dev/null)"
