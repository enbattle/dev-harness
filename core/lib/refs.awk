function is_path(t,   bad, i) {
	bad = " \t<>*{}$|=?()[]@~,;\"'\\"
	for (i = 1; i <= length(bad); i++)
		if (index(t, substr(bad, i, 1))) return 0
	if (t ~ /^-/ || t ~ /^\// || t ~ /^[a-z]+:/) return 0
	if (t ~ /^[0-9.]+$/) return 0
	if (index(t, "/")) return 1
	return t ~ /\.(md|mdx|yml|yaml|json|toml|js|jsx|ts|tsx|mjs|cjs|py|sh|go|rs|rb|txt|cfg|ini|lock|sql|java|kt|swift|c|h|cpp|cs|php|awk)$/
}

function clean(t) {
	sub(/^\.\//, "", t)
	sub(/:[0-9]+(:[0-9]+)?$/, "", t)
	sub(/\/$/, "", t)
	return t
}

{
	line = $0
	if (line ~ /^@[^ \t]+[ \t]*$/) {
		r = line
		sub(/^@/, "", r)
		sub(/[ \t]+$/, "", r)
		printf "%d\t%s\t%s\n", NR, r, "import"
		next
	}
	while (match(line, /`[^`]+`/)) {
		tok = substr(line, RSTART + 1, RLENGTH - 2)
		line = substr(line, RSTART + RLENGTH)
		if (tok ~ /^[^ \t]+[ \t]/) sub(/[ \t].*/, "", tok)
		if (is_path(tok)) {
			kind = (tok !~ /\/$/ && tok !~ /\.[A-Za-z0-9]+(:[0-9]+(:[0-9]+)?)?$/) ? "soft" : "hard"
			if (!index(tok, "/") && (tok ~ /^\.[A-Za-z0-9]+$/ || tok ~ /^[A-Z][A-Za-z0-9]*\.js$/)) kind = "soft"
			tok = clean(tok)
			if (tok != "") printf "%d\t%s\t%s\n", NR, tok, kind
		}
	}
}
