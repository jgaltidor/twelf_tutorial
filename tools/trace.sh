#!/bin/sh
# Run a Twelf query with tracing on, to watch Twelf's search one step at a
# time: each goal, the clause that resolves it, and its subgoals. Because a
# Twelf proof is a logic program, tracing a query on a theorem (preservation,
# progress) shows its cases running on an example. Used by the /walkthrough
# Claude Code skill, and handy on its own.
#
#   tools/trace.sh 'QUERY' [FILE...]
#
# QUERY is one Twelf declaration on one line, usually a %solve, for example
#   tools/trace.sh '%solve _ : progress (of/add (of/len of/str) of/nat) NS.'
# It runs after sources.cfg has been loaded, and after each FILE (say
# let_testing.elf, to use its D-let). Without twelf-server on the PATH, it
# runs itself in the twelf-tutorial Docker image.
set -eu

[ $# -ge 1 ] || { echo "usage: tools/trace.sh 'QUERY' [FILE...]" >&2; exit 2; }
root="$(cd "$(dirname "$0")/.." && pwd)"

if ! command -v twelf-server >/dev/null 2>&1; then
  command -v docker >/dev/null 2>&1 \
    || { echo "trace: need twelf-server or docker on the PATH" >&2; exit 2; }
  exec docker run --rm --platform linux/amd64 -v "$root":/workdir twelf-tutorial \
    tools/trace.sh "$@"
fi
cd "$root"

query="$1"; shift
case "$query" in *"
"*) echo "trace: QUERY must be on one line" >&2; exit 2 ;; esac
loads=""
for f in "$@"; do loads="$loads
loadFile $f"; done

out=$(printf 'set chatter 1\nmake sources.cfg%s\nset chatter 3\nTrace.traceAll\nreadDecl\n%s\nquit\n' \
  "$loads" "$query" | twelf-server 2>&1)
# The server prints %% OK %% when it starts, and each setup command (set
# chatter, make, loadFile, Trace.traceAll) prints one more. Show what follows
# them: the query's trace and result. If a setup command failed, show
# everything.
setup=$(($# + 5))
printf '%s\n' "$out" | awk -v setup="$setup" '
  { line[NR] = $0 }
  /^%% ABORT %%$/ && n < setup { failed = 1 }
  { if (n >= setup) from = from ? from : NR }
  /^%% (OK|ABORT) %%$/ { n++ }
  END { for (i = (failed ? 1 : from); i && i <= NR; i++) print line[i] }'
printf '%s\n' "$out" | tail -n 1 | grep -q '^%% OK %%$'
