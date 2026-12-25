function fail(msg) {
	printf "harness: %s:%d: %s\n", FILENAME, NR, msg | "cat 1>&2"
	failed = 1
	exit 2
}

function trim(s) {
	sub(/^[ \t]+/, "", s)
	sub(/[ \t]+$/, "", s)
	return s
}

function strip_after_quote(v, q,   i, n, ch, rest) {
	n = length(v)
	for (i = 2; i <= n; i++) {
		ch = substr(v, i, 1)
		if (q == "\"" && ch == "\\") { i++; continue }
		if (ch != q) continue
		if (q == "'" && substr(v, i + 1, 1) == "'") { i++; continue }
		rest = substr(v, i + 1)
		if (rest !~ /^([ \t]+#.*)?$/) fail("text after the closing quote; put a comment after a space and '#'")
		return substr(v, 1, i)
	}
	return v
}

function value(raw,   v, c) {
	v = trim(raw)
	if (v == "") return ""
	c = substr(v, 1, 1)
	if (c == "\"" || c == "'") v = strip_after_quote(v, c)
	if (c == "\"") {
		if (length(v) < 2 || substr(v, length(v), 1) != "\"") fail("unterminated double-quoted value")
		v = substr(v, 2, length(v) - 2)
		gsub(/\\\\/, "\001", v)
		gsub(/\\"/, "\"", v)
		gsub(/\001/, "\\", v)
		return v
	}
	if (c == "'") {
		if (length(v) < 2 || substr(v, length(v), 1) != "'") fail("unterminated single-quoted value")
		v = substr(v, 2, length(v) - 2)
		gsub(/''/, "'", v)
		return v
	}
	if (index("[{&*|>!%@`", c)) fail("unsupported YAML syntax (flow collection, anchor, block scalar or tag); use 'key: value' and '- item' lines")
	sub(/[ \t]+#.*$/, "", v)
	v = trim(v)
	if (index(v, ": ")) fail("unquoted value contains ': '; quote it (lists of maps are not supported)")
	return v
}

function path(d, key,   i, p) {
	p = ""
	for (i = 1; i <= d; i++) p = p name[i] "."
	return p key
}

{
	sub(/\r$/, "")
	line = $0
	match(line, /^[ \t]*/)
	if (index(substr(line, 1, RLENGTH), "\t")) fail("tab in indentation; use spaces")
	if (line ~ /^ *(#.*)?$/) next
	if (line == "---") next
	match(line, /^ */)
	ind = RLENGTH
	rest = substr(line, ind + 1)

	if (rest == "-" || substr(rest, 1, 2) == "- ") {
		while (depth > 0 && indent[depth] > ind) depth--
		if (depth == 0) fail("list item without a parent key")
		print path(depth - 1, name[depth]) "[]=" value(substr(rest, 2))
		next
	}

	if (rest !~ /^[A-Za-z0-9_-]+:([ \t]|$)/) fail("expected 'key: value', 'key:', '- item' or a comment")
	key = substr(rest, 1, index(rest, ":") - 1)
	raw = substr(rest, index(rest, ":") + 1)
	while (depth > 0 && indent[depth] >= ind) depth--
	full = path(depth, key)
	if (full in seen) fail("duplicate key '" full "'; keep one")
	seen[full] = 1
	if (trim(raw) == "" || trim(raw) ~ /^#/) {
		depth++
		indent[depth] = ind
		name[depth] = key
		next
	}
	print full "=" value(raw)
}

END {
	if (failed) exit 2
}
