#!/bin/sh
set -u

cd "$(dirname "$0")/.." || exit 2

fail() {
	printf 'consistency: %s\n' "$*"
}

trim() {
	printf '%s' "$1" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'
}

check_claims() {
	[ -f tests/claims ] || {
		fail "tests/claims is missing. Restore it: it maps every documented behavior to the fixtures that prove it."
		return
	}
	seen_ids=" "
	referenced=" "
	while IFS= read -r line; do
		[ -n "$line" ] || continue
		id=$(trim "$(printf '%s' "$line" | cut -d'|' -f1)")
		doc=$(trim "$(printf '%s' "$line" | cut -d'|' -f2)")
		phrase=$(trim "$(printf '%s' "$line" | cut -d'|' -f3)")
		fixtures=$(trim "$(printf '%s' "$line" | cut -d'|' -f4)")
		if [ -z "$id" ] || [ -z "$doc" ] || [ -z "$phrase" ] || [ -z "$fixtures" ]; then
			fail "tests/claims: malformed line '$line'. Use 'ID | doc | phrase from the doc | fixture ...'."
			continue
		fi
		case $seen_ids in *" $id "*) fail "tests/claims: $id is used twice. Give each claim its own ID." ;; esac
		seen_ids="$seen_ids$id "
		if [ ! -f "$doc" ]; then
			fail "tests/claims: $id cites $doc, which does not exist. Point it at the doc that states the claim."
		elif ! grep -qF -- "$phrase" "$doc"; then
			fail "tests/claims: $id: '$phrase' is no longer in $doc. The doc changed: update the claim and check its fixtures still prove it, or delete the claim if the behavior is gone."
		fi
		for f in $fixtures; do
			case $f in
				tests/*) [ -f "$f" ] || fail "tests/claims: $id cites test '$f', which does not exist. Add it or fix the path." ;;
				*)
					[ -d "tests/fixtures/$f" ] || fail "tests/claims: $id cites fixture '$f', which does not exist. Add it or fix the name."
					referenced="$referenced$f "
					;;
			esac
		done
	done <tests/claims

	for d in tests/fixtures/*/; do
		name=$(basename "$d")
		case $referenced in
			*" $name "*) ;;
			*) fail "tests/fixtures/$name is not cited in tests/claims. Add the claim it proves, with the doc phrase that states it." ;;
		esac
	done
}

check_limits() {
	phrases=$(awk -F'|' '$1 ~ /^L-/ && $2 ~ /README\.md/ { p = $3; sub(/^[ \t]+/, "", p); sub(/[ \t]+$/, "", p); print p }' tests/claims)
	awk '/^## Known limits/ { on = 1; next } /^## / { on = 0 } on && /^- / { print }' README.md |
		while IFS= read -r bullet; do
			hit=0
			while IFS= read -r p; do
				[ -n "$p" ] || continue
				case $bullet in *"$p"*) hit=1 ;; esac
			done <<EOF
$phrases
EOF
			[ "$hit" -eq 1 ] || fail "README Known limits bullet has no L- claim in tests/claims: $bullet Add a fixture that shows the limit and an L- claim quoting this bullet."
		done
}

known_keys() {
	sed -n "/^KNOWN_KEYS='/,/'\$/p" core/bin/harness | sed "s/^KNOWN_KEYS='//; s/'\$//" | sort
}

example_keys() {
	awk -f core/lib/config.awk spec/config.example.yml | sed 's/=.*//' | sort -u
}

schema_keys() {
	awk '
		match($0, /^ *"[a-z_]+": \{$/) {
			lvl = (index($0, "\"") - 1) / 2
			name = $0
			sub(/^ *"/, "", name)
			sub(/".*/, "", name)
			nm[lvl] = name
			if (name == "properties") { if (lvl - 1 in path) leaf[path[lvl - 1]] = 0; next }
			if (nm[lvl - 1] != "properties") next
			p = (lvl > 2 && (lvl - 2) in path) ? path[lvl - 2] "." name : name
			path[lvl] = p
			leaf[p] = 1
			order[++n] = p
			next
		}
		/^ *"type": "array"/ {
			lvl = (index($0, "\"") - 1) / 2
			if ((lvl - 1) in path) arr[path[lvl - 1]] = 1
		}
		END { for (i = 1; i <= n; i++) if (leaf[order[i]]) print order[i] (arr[order[i]] ? "[]" : "") }
	' spec/config.schema.json | sort
}

check_config_keys() {
	k=$(known_keys)
	e=$(example_keys)
	s=$(schema_keys)
	[ "$k" = "$e" ] || fail "config keys differ between KNOWN_KEYS in core/bin/harness and spec/config.example.yml:
$(printf '%s\n' "$k" >"${TMPDIR:-/tmp}/hk.$$"; printf '%s\n' "$e" | diff "${TMPDIR:-/tmp}/hk.$$" -; rm -f "${TMPDIR:-/tmp}/hk.$$")
  Add the key to both, and to spec/config.schema.json."
	[ "$k" = "$s" ] || fail "config keys differ between KNOWN_KEYS in core/bin/harness and spec/config.schema.json:
$(printf '%s\n' "$k" >"${TMPDIR:-/tmp}/hk.$$"; printf '%s\n' "$s" | diff "${TMPDIR:-/tmp}/hk.$$" -; rm -f "${TMPDIR:-/tmp}/hk.$$")
  Add the key to both, and to spec/config.example.yml."
}

check_adrs() {
	[ -f docs/adr/README.md ] || fail "docs/adr/README.md is missing. It indexes every ADR."
	nums=" "
	for f in docs/adr/[0-9][0-9][0-9][0-9]-*.md; do
		[ -f "$f" ] || {
			fail "docs/adr/ has no ADRs. Record each design decision as docs/adr/NNNN-title.md."
			return
		}
		base=$(basename "$f")
		num=$(printf '%s' "$base" | cut -c1-4)
		case $nums in *" $num "*) fail "$f: ADR number $num is used twice. Use the next free number." ;; esac
		nums="$nums$num "
		grep -q '^Status: ' "$f" || fail "$f: no 'Status: ' line. Add Accepted, Superseded by NNNN, or Proposed."
		for s in Context Decision Invariants 'Enforced by'; do
			grep -q "^## $s\$" "$f" || fail "$f: no '## $s' section. Every ADR needs Context, Decision, Invariants and Enforced by."
		done
		awk '/^## Enforced by$/ { on = 1; next } /^## / { on = 0 } on && /^- [^ ]/ { n++ } END { exit n ? 0 : 1 }' "$f" ||
			fail "$f: '## Enforced by' has no '- ' entry. Name the check that holds the invariants, or write '- unenforced: <reason>'."
		grep -qF "($base)" docs/adr/README.md 2>/dev/null || fail "$f is not linked from docs/adr/README.md. Add it to the index."
	done
	for f in docs/adr/[0-9][0-9][0-9][0-9]-*.md; do
		grep -oE '(Supersedes|Superseded by) [0-9]{4}' "$f" | awk '{ print $NF }' | while IFS= read -r ref; do
			case $nums in *" $ref "*) ;; *) fail "$f refers to ADR $ref, which does not exist. Fix the number." ;; esac
		done
	done
}

check_changelog() {
	grep -q '^## Unreleased$' CHANGELOG.md 2>/dev/null || fail "CHANGELOG.md needs a '## Unreleased' section. Add one line per change there."
}

report=$(
	check_claims
	check_limits
	check_config_keys
	check_adrs
	check_changelog
)
if [ -n "$report" ]; then
	printf '%s\n' "$report"
	exit 1
fi
echo "consistency: ok"
