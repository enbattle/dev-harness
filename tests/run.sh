#!/bin/sh
set -u
unset HARNESS HARNESS_BEFORE GITHUB_BASE_REF GIT_INDEX_FILE

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
H=$root/core/bin/harness
export H

setup_repo() {
	git init -q . &&
		git symbolic-ref HEAD refs/heads/main &&
		git config user.email harness@example.invalid &&
		git config user.name harness &&
		git config commit.gpgsign false &&
		git config core.hooksPath .git/hooks
}

copy_change() {
	if [ -d "$1/change" ]; then cp -R "$1/change/." .; fi
}

run_case() {
	case_dir=$1
	cd "$2" || return 98
	setup_repo || return 98
	if [ -d "$case_dir/base" ]; then cp -R "$case_dir/base/." .; fi

	if [ -f "$case_dir/script" ]; then
		git add -A && git commit -qm base --allow-empty || return 98
		sh "$case_dir/script"
		return
	fi

	mkdir -p .harness
	if [ -f "$case_dir/config.yml" ]; then
		cp "$case_dir/config.yml" .harness/config.yml
	else
		cp "$root/spec/config.example.yml" .harness/config.yml
	fi
	git add -A && git commit -qm base || return 98

	mode=staged
	if [ -f "$case_dir/mode" ]; then mode=$(cat "$case_dir/mode"); fi
	case $mode in
		staged)
			copy_change "$case_dir"
			git add -A
			"$H" verify --staged
			;;
		worktree)
			copy_change "$case_dir"
			"$H" verify
			;;
		base)
			git checkout -qb feature
			copy_change "$case_dir"
			git add -A
			git commit -qm change
			"$H" verify --base main
			;;
		*)
			echo "unknown mode: $mode"
			return 99
			;;
	esac
}

check_case() {
	want=$(sed -n 1p "$1")
	if [ "$3" != "$want" ]; then printf '  exit %s, want %s\n' "$3" "$want"; fi
	sed 1d "$1" | while IFS= read -r line; do
		[ -n "$line" ] || continue
		sign=$(printf '%s' "$line" | cut -c1)
		text=$(printf '%s' "$line" | cut -c2-)
		if grep -qF -- "$text" "$2"; then hit=1; else hit=0; fi
		case $sign in
			+) [ "$hit" -eq 1 ] || printf '  missing: %s\n' "$text" ;;
			-) [ "$hit" -eq 0 ] || printf '  unexpected: %s\n' "$text" ;;
			*) printf '  bad expect line: %s\n' "$line" ;;
		esac
	done
}

pass=0
fail=0
for case_dir in "$here"/fixtures/*/; do
	case_dir=${case_dir%/}
	name=$(basename "$case_dir")
	if [ $# -gt 0 ] && [ "$name" != "$1" ]; then continue; fi
	work=$(mktemp -d "${TMPDIR:-/tmp}/harness-test.XXXXXX") || exit 2
	out=$work.out
	(run_case "$case_dir" "$work") >"$out" 2>&1
	code=$?
	problems=$(check_case "$case_dir/expect" "$out" "$code")
	if [ -z "$problems" ]; then
		pass=$((pass + 1))
		printf 'ok    %s\n' "$name"
	else
		fail=$((fail + 1))
		printf 'FAIL  %s\n%s\n  --- output ---\n' "$name" "$problems"
		sed 's/^/  | /' "$out"
	fi
	rm -rf "$work" "$out"
done

printf '\n%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
