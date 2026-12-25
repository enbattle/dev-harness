BEGIN { FS = "\t" }

$1 == "comment" {
	n = $4 - $3 + 1
	if (n > 1) printf "comment %s:%s-%s: new code comment (%d lines)\n", $2, $3, $4, n
	else printf "comment %s:%s: new code comment\n", $2, $3
	seen["comment"] = 1
	next
}

$1 == "marker" {
	printf "marker %s:%s: '%s' without a tracked ID\n", $2, $3, $4
	seen["marker"] = 1
	next
}

$1 == "markdown" {
	printf "markdown %s: new markdown file outside the allowed paths\n", $2
	seen["markdown"] = 1
	next
}

$1 == "agents_lines" {
	printf "agents %s: %s lines (max %s)\n", $2, $3, $4
	seen["agents"] = 1
	next
}

$1 == "agents_ref" {
	printf "agents %s:%s: `%s` does not exist\n", $2, $3, $4
	seen["agents"] = 1
	next
}

END {
	allow = ENVIRON["H_MD_ALLOW"]
	gsub(/\n/, ", ", allow)
	if (allow == "") allow = "(none configured)"
	print ""
	print "How to fix:"
	if (seen["comment"]) {
		print "  comment   Delete it and make the code say it: names, types, tests. A comment that"
		print "            excuses a quick fix is the bug. If it records a constraint you cannot"
		print "            change, start it with 'EXTERNAL: <url>'. If it is tracked debt, cite its ID."
	}
	if (seen["marker"]) {
		print "  marker    Fix it now, or record it as tracked debt and cite the ID (pattern: " ENVIRON["H_ID"] "),"
		print "            for example TODO(H-12). Untracked 'for now' code becomes permanent."
	}
	if (seen["markdown"]) {
		print "  markdown  Do not leave notes, plans or summaries in the repo. Put the knowledge where"
		print "            it is enforced (code, types, tests, config), or use an allowed path: " allow "."
	}
	if (seen["agents"]) {
		print "  agents    Move rules up the pyramid (type, lint rule, test) and delete them here."
		print "            Fix or remove references to paths that no longer exist."
	}
}
