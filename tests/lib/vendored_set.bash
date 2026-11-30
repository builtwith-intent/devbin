#!/usr/bin/env bash
# vendored_set.bash -- reading the vendored set the way its users see it.
#
# The tree scans that read every file vendored_paths lists share one lister and
# one rule for which lines a user is shown, so no scan can disagree with another
# about either: neutral.bats, for traces of where devbin was made or used, and
# installhints.bats, for install hints that name Homebrew alone. Each caller
# loads lib/helpers and lib/install first, for vendored_paths and
# vendor_source_path. vendored_scan and vendored_drop need neither, so
# documentation.bats's Homebrew arm reads its docs through vendored_scan too,
# and every scan and filter of what a user reads has one rule for reading it.

# vendored_set_files -- the source path of every file vendored_paths lists,
# one a line. A path it cannot place fails the listing rather than shortening it.
vendored_set_files() {
  local rels rel src
  rels="$(vendored_paths "$DEVBIN_HOME")" || return 1
  while IFS= read -r rel; do
    [ -n "$rel" ] || continue
    src="$(vendor_source_path "$DEVBIN_HOME" "$rel")" || return 1
    printf '%s\n' "$src"
  done <<<"$rels"
  return 0
}

# vendored_scan <out> <i|s> <pattern> <file>... -- append grep's matches to
# <out> as path:line:text, case-insensitive for `i`, which under C folds ASCII
# letters only. Status 2 when <out> cannot be written, when no file is given
# (grep would read stdin), or when grep could not read one, so a scan that saw
# nothing is never read as a clean tree: a redirection that fails exits 1,
# which is grep's "no match".
#
# `-a` under `LC_ALL=C`, ALWAYS, and vendored_drop reads the same way. Without
# `-a`, GNU grep answers a file holding a NUL, or under a UTF-8 locale an
# invalid byte, with "binary file matches" on stderr and NOTHING on stdout, so
# CI's Ubuntu grep would read such a file as clean while macOS's flagged it.
# And under a UTF-8 locale an invalid byte can keep a line from matching even
# with `-a`: BSD grep drops a matching line when the byte comes before the
# match, and either grep misses one whose pattern has to read the byte, so a
# scan run from a UTF-8 terminal could pass a line a run under C flags (issue
# 0205).
vendored_scan() {
  local out="$1" fold="$2" pat="$3" rc=0
  shift 3
  [ "$#" -gt 0 ] || return 2
  : >>"$out" || return 2
  if [ "$fold" = i ]; then
    LC_ALL=C grep -a -H -n -E -i -- "$pat" "$@" >>"$out" || rc=$?
  else
    LC_ALL=C grep -a -H -n -E -- "$pat" "$@" >>"$out" || rc=$?
  fi
  [ "$rc" -le 1 ] || return 2
  return 0
}

# vendored_drop <out> <pattern> <in> -- append to <out> every line of <in> that
# does not match <pattern>, an ERE, read as vendored_scan reads: `-a` under C.
# The filters over a scan's hits go through it, so no filter reads a hit
# another way than the scan that found it. Status 2 when <in> cannot be read or
# <out> written.
vendored_drop() {
  local out="$1" pat="$2" in="$3"
  : >>"$out" || return 2
  LC_ALL=C grep -a -v -E -- "$pat" "$in" >>"$out" || [ "$?" -eq 1 ] || return 2
  return 0
}

# vendored_shown <out> <pattern> <file>... -- append, as path:line:text, every
# line a user reads that matches <pattern>, an ERE: every line of a .md, a
# .yaml or a file under tmpl/, and every line of any other file that is not a
# comment. vendored_scan finds the candidates, as every arm here does -- `-a`
# under C, so neither a NUL nor an invalid byte hides a line, and ERE
# intervals, which mawk misreads inside an alternation -- and vendored_drop
# drops a code file's comment lines. Status 2 when anything could not read, or
# when no file is given.
vendored_shown() {
  local out="$1" pat="$2" f code="$1.code"
  local -a whole=() rest=()
  shift 2
  [ "$#" -gt 0 ] || return 2
  for f in "$@"; do
    case "$f" in
      *.md | *.yaml | */tmpl/*) whole+=("$f") ;;
      *) rest+=("$f") ;;
    esac
  done
  if [ "${#whole[@]}" -gt 0 ]; then
    vendored_scan "$out" s "$pat" "${whole[@]}" || return 2
  fi
  if [ "${#rest[@]}" -gt 0 ]; then
    : >"$code" || return 2
    vendored_scan "$code" s "$pat" "${rest[@]}" || return 2
    # grep -v of a code file's comment lines, NOT awk: BSD awk ends a line at a
    # NUL, so the text after one would be lost from the hit it belongs to.
    vendored_drop "$out" '^[^:]*:[0-9]+:[[:space:]]*#' "$code" || return 2
  fi
  return 0
}

# scan_plant <name> <line>... -- a file of exactly these lines at
# $DEVBIN_TEST_TMPDIR/<name>, its path printed. A <name> with a directory in it
# plants into that directory, which scan_arm reads as one control.
scan_plant() {
  local f="$DEVBIN_TEST_TMPDIR/$1"
  shift
  mkdir -p "${f%/*}" || return 1
  printf '%s\n' "$@" >"$f" || return 1
  printf '%s\n' "$f"
}

# scan_arm <hits> <arm> <remedy> <positive> <negative> <lister> [<arg>...] --
# the three readings every planted-control scan owes: each planted line
# flagged, no innocent line flagged, and no line of the tree flagged, every
# hit named by path and line. <hits> is called as `<hits> <arm> <out>
# <file>...` and writes the lines it flags to <out>, status 0 when it read
# every file. <positive> and <negative> are each a file, or a directory whose
# files are the control. <lister> [<arg>...] prints the tree's files, one a
# line. <remedy> opens the failure that names the tree's hits.
#
# THE ONE PLANTED-CONTROL ARM (issue I8e2d2a8). neutral.bats, workroom.bats and
# installhints.bats each wrote it, and two copies passed with 0 of 0 lines
# flagged: a control with nothing planted compares nothing, so it fails here.
# Each check returns after its fail, so the arm stops under bats' run too,
# where errexit is off.
scan_arm() {
  local hits="$1" arm="$2" remedy="$3" pos="$4" neg="$5" lister="$6"
  local out="$DEVBIN_TEST_TMPDIR/$2.out" rc=0 n want files
  local -a pf nf tf
  shift 6
  if [ -d "$pos" ]; then pf=("$pos"/*); else pf=("$pos"); fi
  if [ -d "$neg" ]; then nf=("$neg"/*); else nf=("$neg"); fi
  # POSITIVE CONTROL: every planted line, not merely some, and at least one.
  want="$(awk 'END { print NR }' "${pf[@]}")" || fail "the $arm scan's control could not be read" || return 1
  [ "$want" -gt 0 ] || fail "nothing is planted for the $arm scan, so its control would compare nothing" || return 1
  "$hits" "$arm" "$out" "${pf[@]}" || rc=$?
  [ "$rc" -eq 0 ] || fail "the $arm scan could not read its control (status $rc)" || return 1
  n="$(awk 'END { print NR }' "$out")"
  [ "$n" -eq "$want" ] || fail "the $arm scan flagged $n of the $want planted lines:
$(cat "$out")" || return 1
  # NEGATIVE CONTROL: nothing innocent, and something innocent to read.
  [ "$(awk 'END { print NR }' "${nf[@]}")" -gt 0 ] ||
    fail "nothing innocent is planted for the $arm scan, so its negative control reads nothing" || return 1
  "$hits" "$arm" "$out" "${nf[@]}" || rc=$?
  [ "$rc" -eq 0 ] || fail "the $arm scan could not read its control (status $rc)" || return 1
  [ ! -s "$out" ] || fail "the $arm scan flags an innocent line:
$(cat "$out")" || return 1
  # THE TREE.
  files="$("$lister" "$@")" || fail "the $arm scan's files could not be listed" || return 1
  [ -n "$files" ] || fail "the $arm scan's file list is empty, so the scan would read nothing" || return 1
  mapfile -t tf <<<"$files"
  "$hits" "$arm" "$out" "${tf[@]}" || rc=$?
  [ "$rc" -eq 0 ] || fail "the $arm scan could not read its files (status $rc)" || return 1
  [ ! -s "$out" ] || fail "$remedy:
$(sed "s|^$DEVBIN_HOME/||" "$out")" || return 1
}
