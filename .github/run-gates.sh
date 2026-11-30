#!/usr/bin/env bash
# run-gates.sh -- the CI gates, BY NAME, and not `check all`, in the Ubuntu and
# macOS jobs, on each job's first shard (issue 0293). One list and one loop,
# here (issue Ie8fa52f): the two jobs each wrote both.
#
# critic is left out: it runs Intent, and CI's runners install no Intent, so
# `check all` refuses there at critic; the commit gate runs the critic on every
# commit before it is pushed. lint is in: the suite no longer lints the whole
# tree (contract.bats keeps only the planted breach that proves the gate
# bites, issue 0357), so this list is where CI lints, and it fails rather than
# skips when shellcheck is missing, as `check lint` does.
#
# The gates are LISTED because `check all` would run critic and refuse. A list
# is how a gate added later goes missing from a runner without anyone noticing,
# so the line after the marker below is read by tests/unit/ci-workflow.bats,
# which holds it equal to check's active options minus critic. Keep the list
# on the line after the marker.
#
# It does not stop at the first failure, for the same reason `all` does not:
# one pass that surfaces every breach.
set -euo pipefail

failed=""
# ci-gates:
for opt in syntax format toolchain lint; do
  bin/devbin check "$opt" || failed="$failed $opt"
done
if [ -n "$failed" ]; then
  printf 'FAILED:%s\n' "$failed"
  exit 1
fi
