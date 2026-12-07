#!/usr/bin/env bats
# testpurge.bats - `bin/devbin test purge` (ST7ae0d61): lib/cmd/test.d/purge,
# and the plan it removes by, purge_plan in lib/runlog.
#
# THE RULE UNDER TEST: a purge removes old runs from tmp/test, and never a run
# that a reader of the runs still needs. Each gate keeps its newest run, each
# run a LATEST_<GATE> pointer names, the run that gives the gate's verdict on
# HEAD, and every run newer than these; a run in flight stays wherever it
# falls. Nothing outside tmp/test goes, no link is followed, and --dry-run
# removes nothing. A purge that kept too little would make a commit read green
# that read failed, the one defect the run logs cannot recover from.

load "../lib/test_helper"

setup() {
  devbin_setup
  export PROJECT_ROOT="$DEVBIN_TEST_TMPDIR"
  # shellcheck source=lib/helpers
  . "$DEVBIN_LIB_DIR/helpers"
  # shellcheck source=lib/runlog
  . "$DEVBIN_LIB_DIR/runlog"
  init_colors off
}
teardown() { devbin_teardown; }

# tp_proj -- a fixture project that declares shell, with devbin installed, on
# stdout. Its tmp/test does not exist until an arm makes it.
tp_proj() {
  mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
}

# tp_run <dir> <stem> <at> -- a run in <dir>: <stem>.out, a line of log, and
# <stem>.errors, an empty seal, both last written at <at>, a UTC minute as
# YYYYMMDDhhmm.
tp_run() {
  mkdir -p "$1"
  printf 'log of %s\n' "$2" >"$1/$2.out"
  : >"$1/$2.errors"
  TZ=UTC touch -t "$3" "$1/$2.out" "$1/$2.errors"
}

# tp_names <dir> -- each name in <dir>, dot names too, one a line, in C order.
# Nothing for a <dir> that is not there.
tp_names() {
  [ -d "$1" ] || return 0
  (cd "$1" && shopt -s dotglob nullglob && for f in *; do printf '%s\n' "$f"; done) | LC_ALL=C sort
}

# tp_git_proj -- tp_proj as a git repository on one clean commit, with tmp/
# ignored, so a gate run in it stands on that commit; on stdout.
tp_git_proj() {
  local proj
  proj="$(tp_proj)" || return 1
  printf 'tmp/\n' >"$proj/.gitignore"
  git -C "$proj" init -q -b main || return 1
  git -C "$proj" add -A || return 1
  git -C "$proj" -c user.name=t -c user.email=t@t commit -qm one || return 1
  printf '%s\n' "$proj"
}

# tp_commit <proj> <text> -- a second clean commit in <proj>: its file holds <text>.
tp_commit() {
  printf '%s\n' "$2" >"$1/file"
  git -C "$1" add file || return 1
  git -C "$1" -c user.name=t -c user.email=t@t commit -qm "$2"
}

# tp_gate <proj> <at> <witness> <command>... -- a sealed run of the gate demo
# in <proj>'s tmp/test on its HEAD, by run_gate, last written at the UTC
# minute <at>; its stem on stdout. <witness> 1 leaves LATEST_DEMO where it
# was (RUNLOG_WITNESS_RUN), and empty moves it to this run. A red <command>
# is a run like any other: its exit is the seal's to record.
tp_gate() {
  local proj="$1" at="$2" witness="$3" before f stem=""
  shift 3
  before="$(tp_names "$proj/tmp/test")"
  (cd "$proj" && PROJECT_ROOT="$proj" RUNLOG_WITNESS_RUN="$witness" run_gate --suffix demo --out-dir tmp/test -- "$@") >/dev/null 2>&1 || true
  for f in "$proj"/tmp/test/*.demo.out; do
    [ -f "$f" ] || continue
    case $'\n'"$before"$'\n' in *$'\n'"${f##*/}"$'\n'*) continue ;; esac
    stem="${f%.out}"
  done
  [ -n "$stem" ] || return 1
  TZ=UTC touch -t "$at" "$stem.out" "$stem.errors"
  printf '%s\n' "${stem##*/}"
}

# tp_verdict <proj> <sha> -- the word of seal_verdict on <sha> over <proj>'s
# tmp/test, on the newest record's platform.
tp_verdict() {
  local v
  v="$(seal_verdict "$1/tmp/test" demo "$2" "")"
  printf '%s\n' "${v%%$'\t'*}"
}

@test "test purge keeps each gate's newest run, removes its older runs and each pointer that names no run, and leaves every other name, and each directory, as it was" {
  local proj d before gone want files runs pointers kept
  proj="$(tp_proj)"
  d="$proj/tmp/test"
  tp_run "$d" 20261101-0900.shell 202611010900
  tp_run "$d" 20261120-1000.shell 202611201000
  tp_run "$d" 20261206-1100.shell 202612061100
  tp_run "$d" 20261102-0800.rust 202611020800
  # An .errors with no .out is a run file of no run.
  printf 'red\n' >"$d/20261005-0700.rust.errors"
  ln -s 20261001-0000.rust.out "$d/LATEST_RUST.out"
  printf '*\n' >"$d/.gitignore"
  printf 'keep\n' >"$d/notes.txt"
  tp_run "$d/sub" 20261001-0000.shell 202610010000
  before="$(tp_names "$d")"
  run_in_project "$proj" test purge
  assert_success
  want="$(printf '%s\n' .gitignore 20261102-0800.rust.errors 20261102-0800.rust.out 20261206-1100.shell.errors 20261206-1100.shell.out notes.txt sub)"
  [ "$(tp_names "$d")" = "$want" ] || fail "tmp/test after the purge: $(tp_names "$d" | tr '\n' ' ') -- $output"
  [ "$(tp_names "$d/sub")" = "$(printf '%s\n' 20261001-0000.shell.errors 20261001-0000.shell.out)" ] ||
    fail "the purge entered tmp/test/sub: $(tp_names "$d/sub" | tr '\n' ' ')"
  assert_output_contains "removed tmp/test/20261101-0900.shell.out"
  assert_output_contains "removed tmp/test/20261005-0700.rust.errors"
  assert_output_contains "removed tmp/test/LATEST_RUST.out"
  # The summary's counts, from what went and what stayed.
  gone="$(LC_ALL=C comm -23 <(printf '%s\n' "$before") <(tp_names "$d"))"
  files="$(grep -c '^[0-9]' <<<"$gone" || true)"
  runs="$(grep -c '^[0-9].*\.out$' <<<"$gone" || true)"
  pointers="$(grep -c '^LATEST_' <<<"$gone" || true)"
  kept="$(tp_names "$d" | grep -c '^[0-9].*\.out$' || true)"
  assert_output_contains "test purge: removed $files file(s) of $runs run(s) and $pointers pointer(s) from tmp/test, and kept $kept run(s)"
}

@test "a run that a LATEST pointer names stays, with every run newer than it, and so does the pointer" {
  local proj d want
  proj="$(tp_proj)"
  d="$proj/tmp/test"
  tp_run "$d" 20261101-0900.shell 202611010900
  tp_run "$d" 20261110-0900.shell 202611100900
  tp_run "$d" 20261120-0900.shell 202611200900
  tp_run "$d" 20261206-0900.shell 202612060900
  ln -s 20261110-0900.shell.out "$d/LATEST_SHELL.out"
  ln -s 20261110-0900.shell.errors "$d/LATEST_SHELL.errors"
  run_in_project "$proj" test purge
  assert_success
  want="$(printf '%s\n' 20261110-0900.shell.errors 20261110-0900.shell.out 20261120-0900.shell.errors 20261120-0900.shell.out \
    20261206-0900.shell.errors 20261206-0900.shell.out LATEST_SHELL.errors LATEST_SHELL.out)"
  [ "$(tp_names "$d")" = "$want" ] || fail "tmp/test after the purge: $(tp_names "$d" | tr '\n' ' ') -- $output"
}

@test "the run that gives a gate's verdict on HEAD stays, so HEAD's sealed green is still found after a purge" {
  local proj head g1
  proj="$(tp_git_proj)"
  head="$(git -C "$proj" rev-parse HEAD)"
  g1="$(tp_gate "$proj" 202611011000 "" true)"
  tp_commit "$proj" two
  tp_gate "$proj" 202611201000 "" true >/dev/null
  git -C "$proj" checkout -q --detach "$head"
  [ "$(tp_verdict "$proj" "$head")" = green ] || fail "the fixture's HEAD reads no green before the purge"
  run_in_project "$proj" test purge
  assert_success
  [ -f "$proj/tmp/test/$g1.out" ] && [ -f "$proj/tmp/test/$g1.errors" ] ||
    fail "the purge removed $g1, the run of HEAD's green: $output"
  run seal_verdict "$proj/tmp/test" demo "$head" ""
  [ "${output%%$'\t'*}" = green ] || fail "HEAD's green is not found after the purge: $output"
  assert_output_contains "$g1.errors"
}

@test "a purge never keeps a commit's older green and removes a newer failed run of it, so no commit reads green that read failed" {
  local proj c r
  proj="$(tp_git_proj)"
  c="$(git -C "$proj" rev-parse HEAD)"
  tp_gate "$proj" 202611011000 "" true >/dev/null
  # A newer red of the same commit, and the newest run, on the next commit:
  # each a witness, so LATEST_DEMO still names the green.
  r="$(tp_gate "$proj" 202611101000 1 false)"
  tp_commit "$proj" two
  tp_gate "$proj" 202611201000 1 true >/dev/null
  [ "$(tp_verdict "$proj" "$c")" = failed ] || fail "the fixture's first commit reads no failure before the purge"
  run_in_project "$proj" test purge
  assert_success
  [ -f "$proj/tmp/test/$r.errors" ] || fail "the purge removed $r, the newer red of $c: $output"
  [ "$(tp_verdict "$proj" "$c")" = failed ] || fail "after the purge, $c reads $(tp_verdict "$proj" "$c")"
}

@test "a run as new as the oldest run kept stays with it, since seal_verdict reads two runs of one commit with one mtime as no verdict" {
  local proj d
  proj="$(tp_proj)"
  d="$proj/tmp/test"
  tp_run "$d" 20261206-1100.shell 202612061100
  tp_run "$d" 20261206-1100-30.shell 202612061100
  tp_run "$d" 20261101-0900.shell 202611010900
  run_in_project "$proj" test purge
  assert_success
  [ "$(tp_names "$d")" = "$(printf '%s\n' 20261206-1100-30.shell.errors 20261206-1100-30.shell.out 20261206-1100.shell.errors 20261206-1100.shell.out)" ] ||
    fail "tmp/test after the purge: $(tp_names "$d" | tr '\n' ' ') -- $output"
}

@test "a run in flight, with its .progress file, stays wherever it falls" {
  local proj d
  proj="$(tp_proj)"
  d="$proj/tmp/test"
  tp_run "$d" 20261101-0900.shell 202611010900
  : >"$d/20261101-0900.shell.out.progress"
  tp_run "$d" 20261206-1100.shell 202612061100
  run_in_project "$proj" test purge
  assert_success
  [ -f "$d/20261101-0900.shell.out" ] && [ -f "$d/20261101-0900.shell.errors" ] && [ -f "$d/20261101-0900.shell.out.progress" ] ||
    fail "the purge removed a run in flight: $(tp_names "$d" | tr '\n' ' ') -- $output"
}

@test "a tmp/test that is a link, or is reached through one, is refused, and nothing where it leads goes" {
  local proj other
  proj="$(tp_proj)"
  other="$DEVBIN_TEST_TMPDIR/othertmp"
  tp_run "$other/test" 20261101-0900.shell 202611010900
  tp_run "$other/test" 20261206-1100.shell 202612061100
  mkdir -p "$proj/tmp"
  ln -s "$other/test" "$proj/tmp/test"
  run_in_project "$proj" test purge
  assert_failure
  assert_output_contains "tmp/test is a link, or is reached through one"
  [ -f "$other/test/20261101-0900.shell.out" ] || fail "the purge removed a run through tmp/test, a link: $output"
  rm "$proj/tmp/test"
  rmdir "$proj/tmp"
  ln -s "$other" "$proj/tmp"
  run_in_project "$proj" test purge
  assert_failure
  assert_output_contains "tmp/test is a link, or is reached through one"
  [ -f "$other/test/20261101-0900.shell.out" ] || fail "the purge removed a run through tmp, a link: $output"
}

@test "a link with a run file's name is no run file, so it stays, and no file is removed through a link" {
  local proj d other f
  proj="$(tp_proj)"
  d="$proj/tmp/test"
  other="$DEVBIN_TEST_TMPDIR/elsewhere"
  tp_run "$other" 20261001-0000.shell 202610010000
  tp_run "$other" 20261002-0000.rust 202610020000
  tp_run "$d" 20261101-0900.shell 202611010900
  tp_run "$d" 20261206-1100.shell 202612061100
  ln -s "$other/20261001-0000.shell.out" "$d/20261001-0000.shell.out"
  ln -s "$other/20261001-0000.shell.errors" "$d/20261001-0000.shell.errors"
  ln -s "$other/20261002-0000.rust.out" "$d/LATEST_RUST.out"
  run_in_project "$proj" test purge
  assert_success
  [ ! -e "$d/20261101-0900.shell.out" ] || fail "the purge did not remove the older run: $output"
  [ -L "$d/20261001-0000.shell.out" ] && [ -L "$d/20261001-0000.shell.errors" ] ||
    fail "the purge removed a link with a run file's name: $output"
  [ -L "$d/LATEST_RUST.out" ] || fail "the purge removed a pointer that names a file: $output"
  for f in 20261001-0000.shell.out 20261001-0000.shell.errors 20261002-0000.rust.out; do
    [ -f "$other/$f" ] || fail "the purge removed $f through a link: $output"
  done
}

@test "--dry-run names each file that a purge would remove, and removes nothing" {
  local proj d before
  proj="$(tp_proj)"
  d="$proj/tmp/test"
  tp_run "$d" 20261101-0900.shell 202611010900
  tp_run "$d" 20261206-1100.shell 202612061100
  ln -s 20261001-0000.shell.out "$d/LATEST_SHELL.out"
  before="$(tp_names "$d")"
  run_in_project "$proj" test purge --dry-run
  assert_success
  assert_output_contains "would remove tmp/test/20261101-0900.shell.out"
  assert_output_contains "would remove tmp/test/20261101-0900.shell.errors"
  assert_output_contains "would remove tmp/test/LATEST_SHELL.out"
  assert_output_contains "nothing was removed"
  [ "$(tp_names "$d")" = "$before" ] || fail "--dry-run changed tmp/test: $(tp_names "$d" | tr '\n' ' ') -- $output"
}

@test "--prior-to removes each run written before its day, the newest and the pointed-at too, with their pointers, and keeps each run after it; <n>d counts back from now" {
  local proj d
  proj="$(tp_proj)"
  d="$proj/tmp/test"
  tp_run "$d" 20261101-0900.shell 202611010900
  tp_run "$d" 20261120-1000.shell 202611201000
  tp_run "$d" 20261206-1100.shell 202612061100
  ln -s 20261120-1000.shell.out "$d/LATEST_SHELL.out"
  ln -s 20261120-1000.shell.errors "$d/LATEST_SHELL.errors"
  tp_run "$d" 20261102-0800.rust 202611020800
  ln -s 20261102-0800.rust.out "$d/LATEST_RUST.out"
  run_in_project "$proj" test purge --prior-to 2026-11-25
  assert_success
  [ "$(tp_names "$d")" = "$(printf '%s\n' 20261206-1100.shell.errors 20261206-1100.shell.out)" ] ||
    fail "tmp/test after --prior-to 2026-11-25: $(tp_names "$d" | tr '\n' ' ') -- $output"
  # 0d is now, so every run, each written before this arm ran, goes.
  run_in_project "$proj" test purge --prior-to=0d
  assert_success
  [ -z "$(tp_names "$d")" ] || fail "tmp/test after --prior-to=0d: $(tp_names "$d" | tr '\n' ' ') -- $output"
}

@test "--prior-to refuses every form but YYYY-MM-DD and <n>d, a missing value and a second --prior-to, and test purge any other word, each with its usage and exit 1, removing nothing" {
  local proj d before form
  proj="$(tp_proj)"
  d="$proj/tmp/test"
  tp_run "$d" 20261101-0900.shell 202611010900
  tp_run "$d" 20261206-1100.shell 202612061100
  before="$(tp_names "$d")"
  for form in 7 1w 7days -1d 123456d 2026-12-7 20261207 2026-02-30 2026-13-01 1969-12-31 "2026-12-07 00:00" 2026-12-07T00:00Z ""; do
    run_in_project "$proj" test purge --prior-to "$form"
    [ "$status" -eq 1 ] || fail "--prior-to '$form' exited $status: $output"
    assert_output_contains "--prior-to takes a day, YYYY-MM-DD, read as 00:00 UTC, or <n>d"
    assert_output_contains "test purge [--prior-to <date>] [--dry-run]"
  done
  run_in_project "$proj" test purge --prior-to
  [ "$status" -eq 1 ] || fail "--prior-to with no value exited $status: $output"
  assert_output_contains "--prior-to needs a date"
  assert_output_contains "test purge [--prior-to <date>] [--dry-run]"
  run_in_project "$proj" test purge --prior-to 1d --prior-to 2d
  [ "$status" -eq 1 ] || fail "a second --prior-to exited $status: $output"
  assert_output_contains "--prior-to is given twice"
  run_in_project "$proj" test purge --force
  [ "$status" -eq 1 ] || fail "an unknown word exited $status: $output"
  assert_output_contains "'--force' is not an argument of test purge"
  [ "$(tp_names "$d")" = "$before" ] || fail "a refused purge changed tmp/test: $(tp_names "$d" | tr '\n' ' ')"
}

@test "a --prior-to day is its 00:00 UTC, counted without date(1), only a real calendar day is one, and <n>d is n whole days before now" {
  local bad
  [ "$(epoch_of_utc_day 1970-01-01)" = 0 ] || fail "1970-01-01"
  [ "$(epoch_of_utc_day 2000-02-29)" = 951782400 ] || fail "2000-02-29, a leap day of a year that 400 divides"
  [ "$(epoch_of_utc_day 2000-03-01)" = 951868800 ] || fail "2000-03-01"
  [ "$(epoch_of_utc_day 2026-12-07)" = 1796601600 ] || fail "2026-12-07"
  [ "$(epoch_of_utc_day 2100-03-01)" = 4107542400 ] || fail "2100-03-01"
  for bad in 2026-02-29 2026-02-30 2026-04-31 2026-13-01 2026-00-10 2026-01-00 2026-1-05 1969-12-31 2100-02-29 "" 7d 20261207; do
    run epoch_of_utc_day "$bad"
    [ "$status" -eq 1 ] && [ -z "$output" ] || fail "epoch_of_utc_day '$bad' gave $status: $output"
  done
  [ "$(purge_cutoff 7d 1000000)" = $((1000000 - 7 * 86400)) ] || fail "7d"
  [ "$(purge_cutoff 007d 1000000)" = $((1000000 - 7 * 86400)) ] || fail "007d"
  [ "$(purge_cutoff 0d 5)" = 5 ] || fail "0d"
  [ "$(purge_cutoff 2000-02-29 5)" = "$(epoch_of_utc_day 2000-02-29)" ] || fail "a day"
  for bad in 1w 7 -1d 123456d; do
    run purge_cutoff "$bad" 5
    [ "$status" -eq 1 ] && [ -z "$output" ] || fail "purge_cutoff '$bad' gave $status: $output"
  done
}

@test "test purge with no tmp/test says so, and succeeds" {
  local proj
  proj="$(tp_proj)"
  run_in_project "$proj" test purge
  assert_success
  assert_output_contains "there is no tmp/test, so there is nothing to remove"
}

@test "test purge reaches devbin's own sub-handler of test in a project that does not own the word" {
  local proj
  proj="$(tp_proj)"
  [ "$(fixture_ask "$proj" option_leaf test purge)" = devbin-sub-handler ] ||
    fail "option_leaf names $(fixture_ask "$proj" option_leaf test purge)"
}

@test "in a project that declares a test option named purge, the project's own option runs, and devbin's purge does not" {
  local proj d
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
commands:
  test:
    options:
      purge:
        summary: the project's own purge
        run: scripts/purge
YAML
  )"
  mkdir -p "$proj/scripts"
  printf '#!/bin/sh\necho "the project'"'"'s own purge ran"\n' >"$proj/scripts/purge"
  chmod +x "$proj/scripts/purge"
  d="$proj/tmp/test"
  tp_run "$d" 20261101-0900.shell 202611010900
  tp_run "$d" 20261206-1100.shell 202612061100
  run_in_project "$proj" test purge
  assert_success
  assert_output_contains "the project's own purge ran"
  [ -f "$d/20261101-0900.shell.out" ] || fail "devbin's purge ran in the project's place: $output"
}
