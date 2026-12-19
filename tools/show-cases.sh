#!/bin/sh
# Print each declaration of a Twelf file as Twelf reconstructs it, with every
# variable's type made explicit, and label the cases of each theorem:
# "case 3 of preservation" is the third `- :` clause for preservation in the
# file, not counting clauses inside %{ ... }% comments. In Twelf there are no
# goals to step through; a case's reconstruction, which says what every
# derivation variable proves, is the closest thing. Used by the /walkthrough
# Claude Code skill, and handy on its own.
#
#   tools/show-cases.sh FILE [NAME]
#
# FILE is a .elf file of this repository; NAME, if given, limits the output to
# the declarations of that type family (theorem or judgment), for example
# preservation or progress-add. Files listed in sources.cfg are loaded after
# the files before them, the test files after all of sources.cfg, and an
# exercise file on its own. Twelf's errors are printed at the end, and the
# exit status is then 1. Without twelf-server on the PATH, it runs itself in
# the twelf-tutorial Docker image (see the README's Quick start to build it).
set -eu

[ $# -ge 1 ] && [ $# -le 2 ] || { echo "usage: tools/show-cases.sh FILE [NAME]" >&2; exit 2; }
root="$(cd "$(dirname "$0")/.." && pwd)"
file="$1"; name="${2:-}"
case "$file" in /*) ;; *) file="$PWD/$file" ;; esac
[ -f "$file" ] || { echo "show-cases: no such file: $1" >&2; exit 2; }
rel="${file#"$root"/}"

if ! command -v twelf-server >/dev/null 2>&1; then
  command -v docker >/dev/null 2>&1 \
    || { echo "show-cases: need twelf-server or docker on the PATH" >&2; exit 2; }
  exec docker run --rm --platform linux/amd64 -v "$root":/workdir twelf-tutorial \
    tools/show-cases.sh "$rel" ${name:+"$name"}
fi
cd "$root"

# The files sources.cfg lists, in order (one per line; % starts a comment).
sources=$(sed -e 's/%.*//' -e 's/[[:space:]]*$//' sources.cfg | grep -v '^$')

# Commands that load what FILE needs quietly, then FILE at chatter 3.
cmds="set chatter 1"
if printf '%s\n' "$sources" | grep -qx "$rel"; then
  for f in $sources; do
    [ "$f" = "$rel" ] && break
    cmds="$cmds
loadFile $f"
  done
else
  case "$rel" in
    exercises/*) ;;
    *) cmds="$cmds
make sources.cfg" ;;
  esac
fi
cmds="$cmds
set chatter 3
loadFile $rel
quit"

printf '%s\n' "$cmds" | twelf-server 2>&1 | awk -v file="$rel" -v want="$name" '
# Index just past the binders {x:A} [x:A] at the start of s.
function skipbinders(s,    i, c, d) {
  i = 1
  while (1) {
    while (substr(s, i, 1) == " ") i++
    c = substr(s, i, 1)
    if (c != "{" && c != "[") return i
    d = 0
    for (; i <= length(s); i++) {
      c = substr(s, i, 1)
      if (c == "{" || c == "[" || c == "(") d++
      else if (c == "}" || c == "]" || c == ")") { d--; if (d == 0) { i++; break } }
    }
  }
}
# The identifier at the start of s (after spaces and opening parentheses).
function headword(s) {
  sub(/^[ (]*/, "", s)
  match(s, /^[^ ().]+/)
  return substr(s, RSTART, RLENGTH)
}
# The type family a declaration is about.
function family(t,    i, c, d, last, rhs) {
  if (substr(t, 1, 1) == "%") {
    # %mode ... (fam ...), %worlds () (fam ...), %total D (fam ...)
    d = 0; last = 0
    for (i = 1; i <= length(t); i++) {
      c = substr(t, i, 1)
      if (c == "(" && d == 0) last = i
      if (c == "{" || c == "[" || c == "(") d++
      else if (c == "}" || c == "]" || c == ")") d--
    }
    return last ? headword(substr(t, last + 1)) : ""
  }
  i = index(t, " : "); if (!i) return ""
  lhs = substr(t, 1, i - 1); rhs = substr(t, i + 3)
  if (lhs != "-" && rhs ~ /(^|[ >])type\.$/) { kind = "decl"; return lhs }
  kind = (lhs == "-") ? "case" : "rule"
  # The conclusion: what follows the last top-level ->, before any " = ".
  rhs = substr(rhs, skipbinders(rhs))
  d = 0; last = 0
  for (i = 1; i < length(rhs); i++) {
    c = substr(rhs, i, 1)
    if (c == "{" || c == "[" || c == "(") d++
    else if (c == "}" || c == "]" || c == ")") d--
    else if (d == 0 && substr(rhs, i, 2) == "->") last = i + 2
    else if (d == 0 && substr(rhs, i, 3) == " = ") break
  }
  if (last) { rhs = substr(rhs, last); rhs = substr(rhs, skipbinders(rhs)) }
  return headword(rhs)
}
function flush(    t, fam, hdr) {
  if (block == "") return
  t = joined; kind = "directive"
  if (query) {
    # A %solve or %query with the answer: the family is the head of the
    # type queried, after "%solve _ :" or "%query 1 * ".
    kind = "query"; t = substr(t, index(t, " ") + 1)
    if (t ~ /^[0-9*]+ [0-9*]+ /) { sub(/^[0-9*]+ [0-9*]+ /, "", t) }
    fam = headword(t)
  } else fam = family(t)
  if (want == "" || fam == want) {
    if (kind == "case") hdr = "case " (++ncase[fam]) " of " fam
    else if (kind == "rule") hdr = "rule " headword(t) " of " fam
    else if (kind == "decl") hdr = "the type family " fam
    else if (kind == "query") hdr = "query"
    else hdr = headword(t) " for " fam
    printf "=== %s\n%s\n", hdr, block
    shown++
  } else if (kind == "case") ++ncase[fam]
  block = ""; joined = ""; query = 0
}
/^\[Opening file / { inside = ($0 == "[Opening file " file "]"); next }
/^\[Closing file / { flush(); inside = 0; next }
/Error:|Warning:/ && /^[^ ]+:[0-9]+\.[0-9]+-[0-9]+\.[0-9]+ / { flush(); inside = 0; inerr = 1 }
/^%% ABORT %%/ { flush(); inside = 0; inerr = 0; aborted = 1; next }
inerr { errors = errors $0 "\n"; next }
!inside { next }
/^%% / { next }
# A query and its answer (lines starting in column 1) stay in one block
# until the next directive.
/^%(solve|query|define)/ { flush(); query = 1 }
/^[^ ]/ && !(query && !/^%/) { flush() }
{ block = (block == "" ? $0 : block "\n" $0); line = $0; sub(/^ +/, "", line)
  joined = (joined == "" ? line : joined " " line) }
END {
  flush()
  if (!shown && !aborted) {
    printf "show-cases: nothing found in %s%s\n", file, (want == "" ? "" : " for " want) > "/dev/stderr"
    exit 1
  }
  if (aborted) { printf "=== Twelf reported errors:\n%s", errors; exit 1 }
}'
