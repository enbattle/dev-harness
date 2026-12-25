BEGIN {
	na = split(ENVIRON["H_ALLOW"], al, "\n")
	nex = split(ENVIRON["H_EXCLUDE"], ex, "\n")
}

function excluded(p,   i) {
	for (i = 1; i <= nex; i++)
		if (ex[i] != "" && index(p, ex[i]) == 1) return 1
	return 0
}

function allowed(p,   i, a, b) {
	b = p
	sub(/.*\//, "", b)
	for (i = 1; i <= na; i++) {
		a = al[i]
		if (a == "") continue
		if (a ~ /\/$/) {
			if (index(p, a) == 1) return 1
		} else if (index(a, "/")) {
			if (p == a) return 1
		} else if (b == a) {
			return 1
		}
	}
	return 0
}

tolower($0) !~ /\.(md|mdx|markdown)$/ { next }
excluded($0) || allowed($0) { next }
seen[$0]++ { next }
{ printf "markdown\t%s\n", $0 }
