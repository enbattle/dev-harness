#!/bin/sh
set -u

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/harness-mut.XXXXXX") || exit 2
trap 'rm -rf "$work"' EXIT

edit() {
	sed "$2" "$1" >"$1.new" && mv "$1.new" "$1"
}

mutate() {
	case $1 in
		phrase) edit README.md 's/An apostrophe in JSX text/A quote in JSX/' ;;
		fixture) mkdir tests/fixtures/orphan ;;
		key) edit spec/config.example.yml 's/^  - vendor\/$/  - vendor\/\
extra: "1"/' ;;
		adr) edit docs/adr/0004-diff-scoped-ratchet.md 's/^## Invariants$/## Rules/' ;;
		limit) edit README.md 's/^## Known limits$/## Known limits\
- A new limit with no fixture./' ;;
		index) edit docs/adr/README.md '/0007-/d' ;;
		changelog) edit CHANGELOG.md 's/^## Unreleased$/## Next/' ;;
		enforcer) edit docs/adr/0011-own-complete-harness.md '/^- unenforced: a judgment call/d' ;;
	esac
}

expected() {
	case $1 in
		phrase) echo "is no longer in README.md" ;;
		fixture) echo "tests/fixtures/orphan is not cited" ;;
		key) echo "config keys differ" ;;
		adr) echo "no '## Invariants' section" ;;
		limit) echo "has no L- claim" ;;
		index) echo "is not linked from docs/adr/README.md" ;;
		changelog) echo "needs a '## Unreleased' section" ;;
		enforcer) echo "has no '- ' entry" ;;
	esac
}

pass=0
fail=0
for m in phrase fixture key adr limit index changelog enforcer; do
	rm -rf "$work/repo"
	mkdir "$work/repo"
	(cd "$root" && tar cf - --exclude .git .) | (cd "$work/repo" && tar xf -)
	out=$(cd "$work/repo" && mutate "$m" && sh tests/consistency.sh 2>&1)
	code=$?
	want=$(expected "$m")
	if [ "$code" -ne 0 ] && printf '%s' "$out" | grep -qF -- "$want"; then
		pass=$((pass + 1))
		printf 'ok    mutation %s\n' "$m"
	else
		fail=$((fail + 1))
		printf 'FAIL  mutation %s: consistency.sh did not report "%s" (exit %s)\n%s\n' "$m" "$want" "$code" "$out"
	fi
done

printf '\n%s mutations caught, %s missed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
