#!/usr/bin/env bats
# onehome.bats - each concern below has one home in devbin's code, and no
# other file spells it. One arm a concern: it is red while a copy stands, and
# green once the copy uses the home. The search roots are the ones the 0066
# and 0079 arms read: lib/, bin/devbin and bin/.devbin/cmd. A comment line is
# not code, so a comment may name the concern.

load "../lib/test_helper"

setup() { devbin_setup; }
teardown() { devbin_teardown; }

# outside_home <home> <ERE> -- each code line under the search roots that
# matches <ERE> and is not in <home>, a path from the tree's root, as
# path:line:text. Status 2 when a root is missing or grep cannot read, and 3
# when <home> holds no match, since a pattern that finds nothing in its own
# home proves nothing.
outside_home() {
  local home="$1" pat="$2" root out rc=0
  local -a roots=(lib bin/devbin bin/.devbin/cmd)
  for root in "${roots[@]}"; do
    [ -e "$DEVBIN_HOME/$root" ] || return 2
  done
  out="$(cd "$DEVBIN_HOME" && LC_ALL=C grep -r -a -H -n -E -- "$pat" "${roots[@]}")" || rc=$?
  [ "$rc" -le 1 ] || return 2
  # pipe-sound: the one exit in the awk program is in its END block, after it
  # has read every line.
  printf '%s\n' "$out" | LC_ALL=C awk -v h="$home:" '
    NF == 0 { next }
    { l = $0; sub(/^[^:]+:[0-9]+:/, "", l) }
    l ~ /^[[:space:]]*#/ { next }
    index($0, h) == 1 { home = 1; next }
    { print }
    END { if (!home) exit 3 }'
}

# bats test_tags=treescan
@test "I636dc0f: the sentence for a command line with no words is spelled in lib/helpers alone" {
  run outside_home lib/helpers 'holds no words, so there is no command to run'
  [ "$status" -eq 0 ] || fail "the scan could not answer (status $status): $output"
  [ -z "$output" ] || fail "the sentence is spelled outside lib/helpers:
$output"
}
