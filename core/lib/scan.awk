BEGIN {
	comments_on = (ENVIRON["H_COMMENTS"] == "deny-new")
	markers_on = (ENVIRON["H_MARKERS"] == "require-id")
	doc_ok = (ENVIRON["H_DOC"] != "deny")
	allow_re = ENVIRON["H_ALLOW"]
	id_re = ENVIRON["H_ID"] == "" ? "" : "(^|[^A-Za-z0-9_])(" ENVIRON["H_ID"] ")([^A-Za-z0-9_]|$)"
	marker_re = "[^a-z0-9_](" tolower(ENVIRON["H_MARKER"]) ")[^a-z0-9_]"
	nex = split(ENVIRON["H_EXCLUDE"], ex, "\n")
	directive_re = "^(eslint-(disable|enable)(-next-line|-line)?([^a-z0-9_-]|$)|eslint-env[ \t]|eslint[ \t][^ \t]+:|global[ \t]|prettier-ignore(-start|-end)?([ \t]|$)|@ts-(ignore|expect-error|nocheck|check)([^a-z0-9_-]|$)|noqa([: \t]|$)|type: ?ignore([[ \t]|$)|shellcheck (disable|enable|source|shell|external-sources)=|pylint: ?(disable|enable|skip-file)|pyright: ?(ignore|basic|strict)([[ \t]|$)|mypy: ?(ignore-errors|disable-error-code)|nolint(:|[ \t]|$)|(istanbul|c8|v8) ignore (next|else|if|file|start|stop)([ \t]|$)|biome-ignore(-all|-start|-end)?[ \t]|deno-(lint|fmt)-ignore(-file)?([ \t]|$)|rubocop: ?(disable|enable|todo)[ \t]|go:(build|generate|embed|noinline|nosplit|linkname|noescape)([ \t]|$)|\\+build[ \t]|nosec([ \t]|$)|nosonar([ \t]|$)|swiftlint:(disable|enable)|clang-format (off|on)([ \t]|$)|-\\*-.*-\\*-|@formatter:(off|on)([ \t]|$)|fmt: ?(off|on|skip)([ \t]|$)|isort: ?(skip|skip_file|off|on)([ \t]|$)|frozen_string_literal: (true|false)([ \t]|$)|pragma: ?no ?(cover|branch)([ \t]|$))"
	license_re = "^(SPDX-License-Identifier:|Copyright[ \t]+([0-9][0-9][0-9][0-9]|\\([Cc]\\)|©|The[ \t])|\\([Cc]\\)[ \t]+[0-9][0-9][0-9][0-9]|©[ \t]*[0-9][0-9][0-9][0-9]|Licensed under the )"
}

function excluded(p,   i) {
	for (i = 1; i <= nex; i++)
		if (ex[i] != "" && index(p, ex[i]) == 1) return 1
	return 0
}

function lang_of(p,   b, e, first) {
	sq = 1
	shq = 0
	b = p
	sub(/.*\//, "", b)
	if (index(b, ".") == 0) {
		first = ""
		if ((getline first < p) <= 0) first = ""
		close(p)
		if (first ~ /^#!.*(node|deno|bun)/) return "slash"
		if (first ~ /^#!.*(python|ruby|perl)/) return "hash"
		if (first ~ /^#!.*sh/) { shq = 1; return "hash" }
		return ""
	}
	e = tolower(b)
	sub(/.*\./, "", e)
	if (e ~ /^(sh|bash|zsh|ksh)$/) { shq = 1; return "hash" }
	if (e ~ /^(py|pyi|rb|pl|pm|r|ex|exs|awk|nim|cr|jl|ps1)$/) return "hash"
	if (e ~ /^(js|jsx|ts|tsx|mjs|cjs|mts|cts|go|rs|java|kt|kts|swift|c|h|cc|cpp|cxx|hpp|hh|cs|scala|dart|php|zig|groovy|gradle|proto|sol)$/) {
		if (e == "rs") sq = 0
		return "slash"
	}
	if (e ~ /^(sql|lua|hs|elm)$/) return "dash"
	return ""
}

function found(s, i) {
	cpos = i
	ctext = substr(s, i)
	return 1
}

function find_comment(s,   i, n, ch, nx, q, j) {
	q = ""
	n = length(s)
	cdoc = 0
	cblock = 0
	for (i = 1; i <= n; i++) {
		ch = substr(s, i, 1)
		if (q != "") {
			if (ch == "\\" && !(q == "'" && shq)) i++
			else if (ch == q) q = ""
			continue
		}
		if (ch == "'" && !sq && lang == "slash") {
			if (substr(s, i + 2, 1) == "'") { i += 2; continue }
			if (substr(s, i + 1, 1) == "\\") {
				j = index(substr(s, i + 2), "'")
				if (j > 0 && j <= 10) { i += 1 + j; continue }
			}
		}
		if (ch == "\"" || (ch == "'" && sq) || (ch == "`" && lang == "slash")) {
			q = ch
			continue
		}
		if (lang == "hash") {
			if (ch == "#" && (i == 1 || substr(s, i - 1, 1) ~ (shq ? "[ \t;|&(]" : "[ \t]"))) return found(s, i)
		} else if (lang == "slash") {
			if (ch != "/") continue
			nx = substr(s, i + 1, 1)
			if (nx == "/") {
				cdoc = (substr(s, i, 3) == "///" || substr(s, i, 3) == "//!") && substr(s, i, 4) != "////"
				return found(s, i)
			}
			if (nx == "*") {
				cblock = 1
				cdoc = (substr(s, i, 3) == "/**" && substr(s, i, 4) != "/**/")
				if (index(substr(s, i + 2), "*/") == 0) inblock = 1
				return found(s, i)
			}
		} else if (lang == "dash") {
			if (ch == "-" && substr(s, i + 1, 1) == "-") return found(s, i)
		}
	}
	return 0
}

function is_directive(ct, l,   b) {
	b = tolower(ct)
	sub(/^(\/\/+!?|\/\*+|#+|--+)[ \t]*/, "", b)
	if (b !~ directive_re) return 0
	if (b ~ /^(global|eslint-env)[ \t]/) return lang == "slash" && ct ~ /^\/\*/
	if (b ~ /^-\*-/) return l <= 2
	return 1
}

function marker_any(s,   low) {
	low = " " tolower(s) " "
	if (!match(low, marker_re)) return ""
	return substr(low, RSTART + 1, RLENGTH - 2)
}

function body(s,   b) {
	b = s
	sub(/^[ \t]*(\/\/+!?|\/\*+!?|\*+\/?|#+|--+)?[ \t]*/, "", b)
	sub(/[ \t]*\*+\/[ \t]*$/, "", b)
	return b
}

function marker_word(s,   low) {
	if (!markers_on) return ""
	low = " " tolower(s) " "
	if (!match(low, marker_re)) return ""
	return substr(low, RSTART + 1, RLENGTH - 2)
}

function unit_start(l) {
	uopen = 1
	ufile = path
	ustart = l
	uend = l
	un = 0
	ublock = 0
	udoc = 1
}

function unit_add(txt, l, isdoc) {
	un++
	utext[un] = txt
	uline[un] = l
	uend = l
	if (!isdoc) udoc = 0
}

function flush(   k, nm, w, first, b, lo, hi, tracked) {
	if (!uopen) return
	uopen = 0
	nm = 0
	if (markers_on) {
		for (k = 1; k <= un; k++) {
			w = marker_word(utext[k])
			if (w != "" && !(id_re != "" && utext[k] ~ id_re)) {
				printf "marker\t%s\t%d\t%s\n", ufile, uline[k], w
				nm++
			}
		}
	}
	if (nm || !comments_on) return
	first = ""
	for (k = 1; k <= un && first == ""; k++) first = body(utext[k])
	if (first ~ license_re) return
	if (doc_ok && udoc) return
	lo = 0
	hi = 0
	tracked = 0
	for (k = 1; k <= un; k++) {
		b = body(utext[k])
		if (b == "") continue
		if (id_re != "" && b ~ id_re && marker_any(b) != "") { tracked++; continue }
		if (allow_re != "" && b ~ ("^(" allow_re ")")) { tracked++; continue }
		if (!lo) lo = uline[k]
		hi = uline[k]
	}
	if (!tracked) printf "comment\t%s\t%d\t%d\n", ufile, ustart, uend
	else if (lo) printf "comment\t%s\t%d\t%d\n", ufile, lo, hi
}

function text_markers(t, l,   s, w) {
	s = t
	gsub(/`[^`]*`/, "", s)
	w = marker_word(s)
	if (w == "") return
	if (id_re != "" && t ~ id_re) return
	printf "marker\t%s\t%d\t%s\n", path, l, w
}

function directive_markers(ct, l,   w) {
	w = marker_word(ct)
	if (w == "") return 0
	if (id_re != "" && ct ~ id_re) return 0
	printf "marker\t%s\t%d\t%s\n", path, l, w
	return 1
}

function rule_token(t) {
	if (t ~ /^(off|on|warn|error|true|false|next|line|file|all|[0-9]+)$/) return 1
	if (t ~ /^[A-Z]+[0-9]+$/) return 1
	if (t ~ /[.:]$/) return 0
	return t ~ /^\[?[@a-z0-9][A-Za-z0-9\/_@.=:-]*[-\/_@.=:0-9][A-Za-z0-9\/_@.=:-]*\]?$/ || t ~ /^\[?[@a-z0-9][A-Za-z0-9_-]*\]$/
}

function ident_list(r) {
	return r ~ /^[A-Za-z_$][A-Za-z0-9_$]*(:[a-z]+)?([ \t]*,[ \t]*[A-Za-z_$][A-Za-z0-9_$]*(:[a-z]+)?)*[ \t]*$/
}

function directive_rest(ct, l,   b, lb, rest, n, tok, k, prose) {
	if (directive_markers(ct, l)) return
	b = ct
	sub(/^(\/\/+!?|\/\*+|#+|--+)[ \t]*/, "", b)
	sub(/[ \t]*\*+\/[ \t]*$/, "", b)
	lb = tolower(b)
	if (lb ~ /^(go:|\+build|-\*-)/) return
	if (!match(lb, directive_re)) return
	if (lb ~ /^(global|eslint-env)[ \t]/) {
		if (!ident_list(substr(b, RLENGTH + 1)) && comments_on) printf "comment\t%s\t%d\t%d\n", path, l, l
		return
	}
	rest = substr(b, RLENGTH + 1)
	sub(/^[ \t:=]+/, "", rest)
	n = split(rest, tok, /[ \t,]+/)
	prose = 0
	for (k = 1; k <= n; k++) {
		if (tok[k] == "") continue
		if (tok[k] == "--" || !rule_token(tok[k])) { prose = 1; break }
	}
	if (!prose) return
	if (id_re != "" && ct ~ id_re) return
	if (allow_re != "" && rest ~ allow_re) return
	if (comments_on) printf "comment\t%s\t%d\t%d\n", path, l, l
}

function directive_line(t, l,   b) {
	b = body(t)
	if (b == "" || b ~ /^[A-Za-z0-9@\/_.-]+([ \t]*,[ \t]*[A-Za-z0-9@\/_.-]+)*[ \t]*,?$/) return
	if (marker_word(t) != "" && !(id_re != "" && t ~ id_re)) {
		directive_markers(t, l)
		return
	}
	if (comments_on) printf "comment\t%s\t%d\t%d\n", path, l, l
}

function handle(t, l) {
	if (lang == "") {
		text_markers(t, l)
		return
	}
	handle_seg(t, l, 1)
}

function handle_seg(t, l, may_full,   full, cont, cl, rem) {
	if (inblock) {
		cl = index(t, "*/")
		if (dirblock) {
			directive_line(cl ? substr(t, 1, cl + 1) : t, l)
			if (cl) {
				inblock = 0
				dirblock = 0
				handle_seg(substr(t, cl + 2), l, 0)
			}
			return
		}
		if (!uopen) unit_start(l)
		unit_add(cl ? substr(t, 1, cl + 1) : t, l, ublockdoc)
		if (cl) {
			inblock = 0
			flush()
			handle_seg(substr(t, cl + 2), l, 0)
		}
		return
	}
	if (!find_comment(t)) {
		flush()
		return
	}
	rem = ""
	if (cblock && !inblock) {
		cl = cpos + 1 + index(substr(t, cpos + 2), "*/")
		ctext = substr(t, cpos, cl + 2 - cpos)
		rem = substr(t, cl + 2)
	}
	if (l == 1 && may_full && t ~ /^#!/) {
		flush()
		return
	}
	if (is_directive(ctext, l)) {
		flush()
		directive_rest(ctext, l)
		if (inblock) dirblock = 1
		if (rem != "") handle_seg(rem, l, 0)
		return
	}
	full = may_full && (substr(t, 1, cpos - 1) ~ /^[ \t]*$/)
	cont = (uopen && ufile == path && l == uend + 1 && !ublock && full && !cblock)
	if (!cont) {
		flush()
		unit_start(l)
	}
	unit_add(ctext, l, cdoc)
	if (cblock) {
		ublock = 1
		ublockdoc = cdoc
		if (!inblock) {
			flush()
			if (rem != "") handle_seg(rem, l, 0)
		}
		return
	}
	if (!full) flush()
}

/^diff --git / {
	flush()
	inhdr = 1
	path = ""
	skip = 1
	next
}

inhdr && /^\+\+\+ / {
	p = substr($0, 5)
	sub(/\t$/, "", p)
	if (substr(p, 1, 1) == "\"" && substr(p, length(p), 1) == "\"") {
		p = substr(p, 2, length(p) - 2)
		gsub(/\\\\/, "\001", p)
		gsub(/\\"/, "\"", p)
		gsub(/\001/, "\\", p)
	}
	if (substr(p, 1, 2) == "b/") {
		path = substr(p, 3)
		skip = excluded(path)
		lang = lang_of(path)
		if (lang == "" && !markers_on) skip = 1
	}
	next
}

/^@@ / {
	flush()
	inhdr = 0
	inblock = 0
	dirblock = 0
	if (match($0, /\+[0-9]+/)) ln = substr($0, RSTART + 1, RLENGTH - 1) + 0
	next
}

inhdr { next }

/^ / {
	ln++
	next
}

/^\+/ {
	added = substr($0, 2)
	sub(/\r$/, "", added)
	if (!skip && path != "") handle(added, ln)
	ln++
	next
}

END { flush() }
