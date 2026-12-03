#!/usr/bin/env bats
# onehome.bats - each concern below has one home in devbin's code, and no
# other file spells it. One arm a concern: it is red while a copy stands, and
# green once the copy uses the home. The search roots are the ones the 0066
# and 0079 arms read: lib/, bin/devbin and bin/.devbin/cmd. A comment line is
# not code, so a comment may name the concern. An arm whose concern lives in
# the tests names its own roots, eg tests/lib and tests/unit.

# Each arm gives its ERE in single quotes, so that a $ in it is the ERE's.
# shellcheck disable=SC2016
load "../lib/test_helper"

setup() { devbin_setup; }
teardown() { devbin_teardown; }

# outside_home <home> <ERE> [<root>...] -- each code line under the roots that
# matches <ERE> and is not in <home>, as path:line:text. A root is a path from
# the tree's root; with none given they are lib, bin/devbin and bin/.devbin/cmd.
# This file is never searched: each arm's ERE is written in it, and an ERE can
# match its own text. <home> is a file, a
# path from the tree's root, or one function in it, as <path>:<function>: the
# lines from the function's `<function>() {` to its closing `}` at the start of
# a line, or its one line. Status 2 when a root is missing or grep cannot read,
# and 3 when <home> holds no match, since a pattern that finds nothing in its
# own home proves nothing. A function that is not in the file holds no match,
# so every match is printed as outside it.
outside_home() {
  local home="$1" pat="$2" file fn="" span="" root out rc=0
  local -a roots=(lib bin/devbin bin/.devbin/cmd)
  [ "$#" -le 2 ] || roots=("${@:3}")
  file="${home%%:*}"
  [ "$file" = "$home" ] || fn="${home#*:}"
  for root in "${roots[@]}"; do
    [ -e "$DEVBIN_HOME/$root" ] || return 2
  done
  if [ -n "$fn" ]; then
    span="$(LC_ALL=C awk -v f="$fn" '
      !s && index($0, f "() {") == 1 { s = NR; if ($0 ~ /}[[:space:]]*$/) { e = NR; exit } next }
      s && /^}/ { e = NR; exit }
      END { if (s && e) print s " " e }' "$DEVBIN_HOME/$file")" || return 2
  fi
  out="$(cd "$DEVBIN_HOME" && LC_ALL=C grep -r -a -H -n -E -- "$pat" "${roots[@]}")" || rc=$?
  [ "$rc" -le 1 ] || return 2
  # pipe-sound: the one exit in the awk program is in its END block, after it
  # has read every line.
  printf '%s\n' "$out" | LC_ALL=C awk -v h="$file:" -v fn="$fn" -v span="$span" '
    BEGIN { lo = 1; hi = 0; if (span != "") { split(span, s, " "); lo = s[1] + 0; hi = s[2] + 0 } }
    NF == 0 { next }
    index($0, "tests/unit/onehome.bats:") == 1 { next }
    { l = $0; sub(/^[^:]+:[0-9]+:/, "", l) }
    l ~ /^[[:space:]]*#/ { next }
    index($0, h) == 1 {
      n = substr($0, length(h) + 1); sub(/:.*/, "", n); n += 0
      if (fn == "" || (n >= lo && n <= hi)) { home = 1; next }
    }
    { print }
    END { if (!home) exit 3 }'
}

# assert_one_home <home> <ERE> [<root>...] -- fail unless <ERE> matches a code
# line in <home> and no code line outside it under the roots (outside_home),
# naming each line found.
assert_one_home() {
  local out rc=0
  out="$(outside_home "$@")" || rc=$?
  case "$rc" in
    0) [ -z "$out" ] || fail "spelled outside $1:
$out" ;;
    3) fail "$1 holds no line that matches '$2', so the scan proves nothing; it found:
${out:-nothing}" ;;
    *) fail "the scan could not answer (status $rc)" ;;
  esac
}

# bats test_tags=treescan
@test "I3ed44da: a leg host's paths under ~/work are written in release_leg_layout alone" {
  # A variable or %s before -leg is a name built in code; release's page names
  # the layout to its reader as <project>-leg, which is no copy.
  assert_one_home lib/release.legs:release_leg_layout '(%s|[$][{]?[[:alnum:]_]+[}]?)-leg(\.(git|lock|cache)|-)'
}

# bats test_tags=treescan
@test "I8a36ebc: a cut's background leg is tracked, read once ended, and stopped by the leg tracker in lib/release.steps alone" {
  assert_one_home lib/release.steps:release_track_running 'release_job_running "'
  assert_one_home lib/release.steps:release_track_stop 'release_run_stop [_[:alnum:]]'
  assert_one_home lib/release.steps:release_track_ended 'ended \(exit %s\) at %s, and the newest record of it reads'
}

# bats test_tags=treescan
@test "I3886dc4: a path below a root is checked in relative_path_problem alone, so notes.run and ci-state --fires write no rule of their own" {
  # The empty-segment arm of the rule, as a case pattern beside its others.
  assert_one_home lib/helpers:relative_path_problem '[|] \*//\*'
  # The notes check kept no case of its own for a .. segment.
  ! grep -nE '\*/\.\./\*' "$DEVBIN_HOME/lib/release.notes" "$DEVBIN_HOME/lib/cmd/ci-state" ||
    fail "a .. segment is refused outside relative_path_problem (above)"
}

# bats test_tags=treescan
@test "I636dc0f: the sentence for a command line with no words is spelled in lib/helpers alone" {
  assert_one_home lib/helpers 'holds no words, so there is no command to run'
}

# bats test_tags=treescan
@test "Iccdf70b: the keg that holds a libexec root is worked out in brew_keg_root alone" {
  assert_one_home lib/helpers:brew_keg_root '%/libexec\}'
}

# bats test_tags=treescan
@test "Ief33ca5: a path's runs of slashes are squeezed in path_tidy alone" {
  assert_one_home lib/helpers:path_tidy '\\/\\//\\/'
}

# bats test_tags=treescan
@test "I2175c77: the usage line of a command that takes an option is formed in options_usage_line alone" {
  assert_one_home lib/builtins:options_usage_line 'usage: %s %s <%s\|all>'
}

# bats test_tags=treescan
@test "Ifa79c59: a row of the release, macos or formula schema is found by its key in _cfg_table_row alone" {
  assert_one_home lib/config:_cfg_table_row '\[ "[$]key" = "[$]want" \]'
}

# bats test_tags=treescan
@test "Ifa79c59: a schema key read in the wrong shape, or one the schema lacks, is refused in _cfg_table_default alone" {
  assert_one_home lib/config:_cfg_table_default 'schema has no '
}

# bats test_tags=treescan
@test "I3986c9b: no code line restates a default of the macos or formula table, so each default is stated in its row alone" {
  # The defaults are read from the tables' text in lib/config. A restatement
  # is a default after the word `default ` or `default, `, the forms the
  # messages took, with no word character before the word or after the
  # default, so a name that ends in `default` is not the word, on a code line
  # under the search roots; the help pages (.md) and the reference (.yaml) are
  # docs, which restate defaults. The default is matched as text, never as a
  # pattern.
  local defs d out rc hits=""
  defs="$(LC_ALL=C awk '/^_DEVBIN_(MACOS|FORMULA)_SCHEMA="/ { f = 1; next } f && /^"/ { f = 0 } f && NF >= 3 { $1 = ""; $2 = ""; sub(/^ +/, ""); print }' "$DEVBIN_HOME/lib/config")"
  [ -n "$defs" ] || fail "lib/config's macos and formula tables show no default"
  while IFS= read -r d; do
    rc=0
    out="$(cd "$DEVBIN_HOME" && LC_ALL=C grep -r -a -H -n -F --exclude='*.md' --exclude='*.yaml' -- "$d" lib bin/devbin bin/.devbin/cmd)" || rc=$?
    [ "$rc" -le 1 ] || fail "the scan could not read the tree (grep status $rc)"
    out="$(D="$d" LC_ALL=C awk '
      BEGIN { split("default |default, ", form, "|") }
      { l = $0; sub(/^[^:]+:[0-9]+:/, "", l) }
      l ~ /^[[:space:]]*#/ { next }
      {
        for (j = 1; j in form; j++) {
          s = l
          w = form[j] ENVIRON["D"]
          while ((i = index(s, w)) > 0) {
            if ((i == 1 || substr(s, i - 1, 1) !~ /[A-Za-z0-9_]/) && substr(s, i + length(w), 1) !~ /[A-Za-z0-9_]/) { print; next }
            s = substr(s, i + 1)
          }
        }
      }' <<<"$out")"
    hits="$hits${out:+$out
}"
  done <<<"$defs"
  [ -z "$hits" ] || fail "a default of the macos or formula table is restated outside its row:
$hits"
}

# bats test_tags=treescan
@test "I6a89b39: a sequence's item is read by its index in cfg_items alone" {
  assert_one_home lib/config:cfg_items 'cfg_get "[^"]*\.[$][a-z_]*i"'
}

# bats test_tags=treescan
@test "Icfbf1ab: the tests' one fake gh answers the release core's gh verbs, in release_fixtures alone" {
  assert_one_home tests/lib/release_fixtures.bash '"(run (list|view)|release download)"( \||\))|= "(run (list|view)|release download)"' tests/lib tests/unit
}

# bats test_tags=treescan
@test "Ic3edacd: the tests write a manifest's header in stub_manifest alone" {
  assert_one_home tests/lib/test_helper.bash:stub_manifest "printf '# devbin_version: " tests/lib tests/unit
}

# bats test_tags=treescan
@test "Ic3edacd: the tests change a line of a manifest's header in set_header alone" {
  assert_one_home tests/lib/test_helper.bash:set_header '\^# (source_commit|devbin_version|source|kind): \.\*[|/]|\^# (source_commit|devbin_version|source|kind):/d|index\(\$0, k\) == 1' tests/lib tests/unit
}

# bats test_tags=treescan
@test "Iad38f9d: the tests read /bin/bash's major version against devbin's floor in require_old_bin_bash alone" {
  assert_one_home tests/lib/test_helper.bash:require_old_bin_bash "printf \"?%s\"? \"\\\$\\{BASH_VERSINFO\\[0\\]\\}\"'" tests/lib tests/unit
}

# bats test_tags=treescan
@test "I8222ed5: the tests read the states a release row can be in from the core, in row_states_read alone" {
  assert_one_home tests/lib/release_fixtures.bash:row_states_read 'done\|already\|skipped|_RELEASE_ROW_STATES\[@\]' tests/lib tests/unit
}

# bats test_tags=treescan
@test "I060f617: the tests run a command on a fresh pty through script(1) in run_tty_eof alone" {
  assert_one_home tests/lib/test_helper.bash:run_tty_eof 'script -q' tests/lib tests/unit
}

# bats test_tags=treescan
@test "Ic289a29: the tests write a fake tool that prints ran:<tool> args=<argv> in fakebin alone" {
  assert_one_home tests/lib/test_helper.bash:fakebin "\"ran:%s args=(\\\$\\*|%%s)|\"ran:[a-z]+ args=\\\$\\*\"\\\\n' >\"\\\$[a-z]+/fakebin/" tests/lib tests/unit
}

# bats test_tags=treescan
@test "I1d435f6: the OS name is mapped to the platform word in platform_word_of alone, the tests included" {
  assert_one_home lib/helpers:platform_word_of "Darwin\\) [a-z_]+=?macos|Linux\\) [a-z_]+=?linux|Darwin\\) printf .macos" lib bin/devbin bin/.devbin/cmd tests/lib tests/unit
}

# bats test_tags=treescan
@test "Ibc1def1: the tests witness that nothing was written under a tree in tree_snapshot alone" {
  assert_one_home tests/lib/test_helper.bash:tree_snapshot '-exec cksum \{\} \+' tests/lib tests/unit
}

# bats test_tags=treescan
@test "Ie54e77f: the tests resolve a gate's LATEST_<SUFFIX> pointer in seal_of alone" {
  assert_one_home tests/lib/test_helper.bash:seal_of 'readlink -f[^)]*LATEST_|readlink -f "\$p"' tests/lib tests/unit
}

# bats test_tags=treescan
@test "If41974d: the tests add a built-in under a fixture config's commands: in enable_builtin alone" {
  assert_one_home tests/lib/release_fixtures.bash:enable_builtin 'commands:\\n  release:\\n    enabled: true\\n/|/\^commands:\$/ \{ print|r && /\^    enabled: true\$/' tests/lib tests/unit
}

# bats test_tags=treescan
@test "I8e2d2a8: the tests read a planted-control scan's three controls in scan_arm alone" {
  assert_one_home tests/lib/vendored_set.bash:scan_arm 'flagged \$n of the \$want planted lines' tests/lib tests/unit
}

# bats test_tags=treescan
@test "I88f4f36: the tests stub the catalog row run_builtin_gate reads, and the run_gate that reports its source, in test_helper alone" {
  assert_one_home tests/lib/test_helper.bash 'builtin_option_suffix\(\) \{ printf|s="\(no --source passed\)"' tests/lib tests/unit
}

# bats test_tags=treescan
@test "Ie80d3be: the tests set up a formula publish, its template, tap config and brew stub, in release_fixtures alone" {
  assert_one_home tests/lib/release_fixtures.bash '\\tinsteadOf = ssh://git@github\.com/|\[ "\$1" = --repository \]|cp "\$DEVBIN_HOME/packaging/homebrew/devbin\.rb" "\$(proj|1)/' tests/lib tests/unit
}

# bats test_tags=treescan
@test "I6c9c291: the tests make a PATH without a tool in path_without alone" {
  assert_one_home tests/lib/test_helper.bash 'ln -sf? "\$\(command -v "\$[a-z]+"\)"|colon_split "\$PATH" entries' tests/lib tests/unit
}

# bats test_tags=treescan
@test "I73678d9: the tests run awk over a log as bytes in log_awk alone, its stand-ins included" {
  assert_one_home lib/helpers:log_awk 'LC_ALL=C awk "\$@"' lib tests/lib tests/unit
}

# bats test_tags=treescan
@test "I4b5a60a: the tests make a project that declares rust in rustproj alone" {
  assert_one_home tests/lib/test_helper.bash:rustproj '^rustproj(_norebuild)?\(\) \{' tests/lib tests/unit
}

# bats test_tags=treescan
@test "I847845a: the rust fixture's name is written in tests/lib/test_helper.bash alone, so no test writes its config inline" {
  # A project block of its own, or mkproj called with the fixture's name, is a
  # copy of the fixture: rust_config prints the block, rustproj_with adds lines.
  assert_one_home tests/lib/test_helper.bash '(name: |mkproj |RUSTPROJ_NAME=)rustdemo' tests/lib tests/unit
}

# bats test_tags=treescan
@test "I70003ef: the name of a gate command's active-options variable is formed in active_options_var alone" {
  assert_one_home lib/builtins:active_options_var 'DEVBIN_ACTIVE_%s'
}

# bats test_tags=treescan
@test "Ib2e39e1: where a path that need not exist lands is worked out in path_place alone" {
  assert_one_home lib/helpers:path_place 'rest="[^"]*[$][{][a-z_]+##[*]/[}]'
}

# bats test_tags=treescan
@test "I5771f89: whether a path is at or below a directory is asked up its ancestors in path_at_or_below alone" {
  assert_one_home lib/helpers:path_at_or_below '\[ "[$]x" -ef '
}

# bats test_tags=treescan
@test "Ie86d576: the names of cargo's config file are written in cargo_config_names alone" {
  local out rc=0
  out="$(outside_home lib/helpers:cargo_config_names 'config\.toml|\.cargo/config')" || rc=$?
  [ "$rc" -eq 0 ] || fail "the scan did not read the whole tree, or lib/helpers:cargo_config_names holds no match (status $rc):
$out"
  # devbin's help pages name the files to their reader, in prose, so a line of
  # lib/pages is no copy.
  out="$(LC_ALL=C awk 'NF && !/^lib\/pages\//' <<<"$out")"
  [ -z "$out" ] || fail "spelled outside lib/helpers:cargo_config_names:
$out"
}

# bats test_tags=treescan
@test "I2043a15: the Swift corpus that fmt swift and check format share, and swift-format's install hint, are written in lib/gatecmd alone" {
  assert_one_home lib/gatecmd '-name Carthage|swift\.org/install'
}

# bats test_tags=treescan
@test "I5489492: a run's id and its stamp are minted in lib/runlog alone" {
  assert_one_home lib/runlog "printf '%04x%04x'|date -u \\+%Y%m%d-%H%M"
}

# bats test_tags=treescan
@test "I5a59d09: a critic gate's armed census is read in critic_require_armed alone" {
  assert_one_home lib/critic:critic_require_armed '\.armed // empty|armed in total|\.census|\.arming'
}

# bats test_tags=treescan
@test "I70f93a5: the command that runs a bats suite, whole in lanes or targeted, is formed in bats_suite_cmd alone" {
  assert_one_home lib/batsuite:bats_suite_cmd '--negative-filter|/bats-lanes" "\$PROJECT_ROOT'
}

# bats test_tags=treescan
@test "I59564bc: a Markdown table is rendered in md_table alone" {
  assert_one_home lib/helpers:md_table 'k < w\[i\] \+ 2'
}

# bats test_tags=treescan
@test "I23456ca: the kinds of release notes, and notes.run beside them, live in lib/helpers alone" {
  assert_one_home lib/helpers:notes_kind_why 'changelog \| releases \| command\)|changelog, releases or command'
  assert_one_home lib/helpers:notes_run_why 'under notes\.kind: command'
}

# bats test_tags=treescan
@test "Ice78f11: the forms of a declared wait and a declared size are tested in release_seconds and release_kib, and worded in lib/helpers, alone" {
  assert_one_home lib/helpers:release_seconds '\[smh\]'
  assert_one_home lib/helpers:release_kib '\[MG\]'
  local out rc=0
  out="$(outside_home lib/helpers 'whole number of (s, m or h|M or G)')" || rc=$?
  [ "$rc" -eq 0 ] || fail "the scan did not read the whole tree, or lib/helpers holds no match (status $rc):
$out"
  # The reference configuration tells its reader each key's form, in prose,
  # so a line of lib/config.reference.yaml is no copy.
  out="$(LC_ALL=C awk 'NF && !/^lib\/config\.reference\.yaml:/' <<<"$out")"
  [ -z "$out" ] || fail "worded outside lib/helpers:
$out"
}

# bats test_tags=treescan
@test "I7ebd0a6 and Id576a62: the vendored runtime's place and the manifest's are written in lib/helpers alone, and code builds each path from them" {
  # Each form a path in code takes: joined to a root, a case pattern, a printf
  # format, a strip, a test, an assignment, a find -path glob, an awk regex.
  # A sentence a user reads names the place in prose, and none of these match it.
  assert_one_home lib/helpers '/bin/\.devbin/lib"|bin/\.devbin/lib/[?*%]|#bin/\.devbin/lib|!= bin/\.devbin/lib|="bin/\.devbin/lib|\*/bin/\.devbin/|\\/bin\\/\\\.devbin'
  assert_one_home lib/helpers 'bin/\.devbin/manifest\.sha256["'"'"']'
}

# bats test_tags=treescan
@test "I62ff8a7: what a count is, as a seal line carries it, lives in is_count alone" {
  assert_one_home lib/helpers:is_count '\{0,14\}'
}

# bats test_tags=treescan
@test "Icd9f502: the directories every cargo walk prunes are written in lib/helpers alone, and check autotests walks with them" {
  assert_one_home lib/helpers '-name (deps|_build|\.venv|\.worktrees)[ )\\]|\.direnv deps'
}

# bats test_tags=treescan
@test "I7f56020: a word is tested against a list in _word_in and in_list alone, never as a substring of a list padded with spaces" {
  # The refused form has no home: in_list's comment names it, and a comment is
  # no code line, so the scan finds nothing there (status 3) and must find
  # nothing anywhere else.
  local out rc=0
  out="$(outside_home lib/helpers:in_list '\*" [^" ]+ "\*')" || rc=$?
  [ "$rc" -eq 3 ] || fail "the scan could not answer, or found the form in in_list itself (status $rc):
$out"
  out="$(LC_ALL=C awk '/^lib|^bin/' <<<"$out")"
  [ -z "$out" ] || fail "a word is tested as a substring of a padded list:
$out"
}

# bats test_tags=treescan
@test "Ic8fe2c2: a test sets a path to mode 000 and skips where it stays readable in make_unreadable alone, so each such arm has the CI rule" {
  # The copy is two lines and more, so a line scan cannot see it: a chmod 000
  # of a path, then at once an `if [ -r <path> ]` that skips. An arm whose path
  # goes mode 000 inside the run it drives reads it after the run, and is no
  # copy; nor is one that runs half of its case where the path stays readable.
  local out files
  files="$(cd "$DEVBIN_HOME" && printf '%s\n' tests/unit/*.bats | wc -l)"
  [ "$files" -gt 1 ] || fail "no test files to scan, so this proves nothing"
  out="$(cd "$DEVBIN_HOME" && LC_ALL=C awk '
    FNR == 1 { p = ""; want = 0 }
    p != "" && index($0, "if [ -r " p " ]") {
      hit = FILENAME ":" FNR
      if ($0 ~ /skip /) { print hit; p = ""; next }
      want = 1; p = ""; next
    }
    want && /^[[:space:]]*skip / { print hit; want = 0 }
    want && /^[[:space:]]*fi$/ { want = 0 }
    { p = "" }
    /^[[:space:]]*chmod 000 "[^"]+"$/ { p = $0; sub(/^[[:space:]]*chmod 000 /, "", p) }
  ' tests/unit/*.bats)"
  [ -z "$out" ] || fail "a test sets mode 000 and skips by hand, with no CI rule; make_unreadable is the way:
$out"
}

# bats test_tags=treescan
@test "Id584cc6: clearing git's local variables, and its two refusals, are written in require_git_local_env_cleared alone" {
  assert_one_home lib/helpers:require_git_local_env_cleared 'the line naming them could not be written|cannot list its local variables'
}

# bats test_tags=treescan
@test "I4dae3c1: which tag is the newest release is read in lib/release.steps alone" {
  assert_one_home lib/release.steps 'release_versions "'
}

# bats test_tags=treescan
@test "I64911b1: where a leg's pairs come back to is built in release_leg_dir alone" {
  # A legs directory under the run logs, as /legs/ with a format or a variable
  # after it. refs/devbin/legs/ is a ref on the host, which the [^n] leaves out.
  assert_one_home lib/release.legs:release_leg_dir '[^n]/legs/(%s|[$])'
}

# bats test_tags=treescan
@test "I5aaec85: a run record's time is spelled in runlog_clock alone, the leg host's lines included" {
  assert_one_home lib/runlog:runlog_clock '%Y-%m-%dT%H:%M:%SZ'
}

# bats test_tags=treescan
@test "Ie35e206: a formula template's def install line is matched in install_def_indent alone" {
  assert_one_home lib/cmd/formula:install_def_indent 'install\[\[:blank:\]\]\*'
}

# bats test_tags=treescan
@test "Id1224d8: the remotes a release pushes to, and the check that each names one, are written in cut_remotes and cut_remote_problem alone" {
  # lib/config reads the list too, to validate it, which is no reading of the
  # remotes a cut pushes to.
  assert_one_home lib/cmd/release:cut_remotes 'cfg_release_list remotes' lib/cmd bin/devbin bin/.devbin/cmd
  assert_one_home lib/cmd/release:cut_remote_problem 'is declared and does not exist'
}

# bats test_tags=treescan
@test "I1e137db: whether a remote names release.publish.url's repository is asked in publish_url_naming alone" {
  # release_remote_naming is also asked once per remote by the cut's
  # pre-flight, of one remote it names, which is another question.
  assert_one_home lib/cmd/release:publish_url_naming 'release_remote_naming "[$]1"|release_remote_naming "[$]url"'
}

# bats test_tags=treescan
@test "Ibda348f: a commit's release.snapshot.list is read in _snapshot_list_specs alone" {
  assert_one_home lib/cmd/release:_snapshot_list_specs 'pathlist_specs "|holds no such file to read|[}] names no path'
}

# bats test_tags=treescan
@test "If9b70cd: a run record's commit line is written and read in lib/runlog alone" {
  assert_one_home lib/runlog '  commit: '
}

# bats test_tags=treescan
@test "Ief0fb1f: the releases layout's paths are written in lib/release.notes' three constants alone" {
  # _NOTES_RELEASES_DIR, _NOTES_CHANGELOG and _NOTES_INDEX are the home: each
  # code line of the file that names a path of the layout, and is not one of
  # them, is a copy.
  local out
  out="$(LC_ALL=C awk '
    /^[ \t]*#/ || /^_NOTES_(RELEASES_DIR|CHANGELOG|INDEX)=/ { next }
    /(^|[^_A-Z])RELEASES(\/|\.md)|CHANGELOG\.md/ { print FILENAME ":" FNR ":" $0 }
  ' "$DEVBIN_HOME/lib/release.notes")" || fail "awk could not read lib/release.notes"
  [ -z "$out" ] || fail "a path of the layout is written outside its constant:
$out"
  grep -qx '_NOTES_RELEASES_DIR="RELEASES"' "$DEVBIN_HOME/lib/release.notes" ||
    fail "lib/release.notes holds no _NOTES_RELEASES_DIR, so the arm reads nothing"
}

# bats test_tags=treescan
@test "Ibc8b16d: the release repository's refusal is made bare in release_repo_reason alone, and no caller strips its prefixes" {
  assert_one_home lib/release.steps:release_repo_reason 'release_repo "|#[*]?release: [}]'
}

# bats test_tags=treescan
@test "Ic191d24: the binaries' archive's name and root are made and checked in release_bin_plan alone" {
  assert_one_home lib/release.macos:release_bin_plan 'release_bin_(archive|name_problem|root_problem) "|release_bin_fill "[$]4"|release_bin_fill "[$]root|release_bin_fill "[$]bins_root'
}

# bats test_tags=treescan
@test "Ibdea0b1: the line that tells a cut an attach happened opens with RELEASE_PUBLISHED_WORD, in lib/release.macos alone" {
  assert_one_home lib/release.macos 'published:[ "]'
  # The cut's stand-ins for macos read the word too. macos.bats asserts the line
  # macos prints, which is the behaviour under test, so it keeps the words.
  assert_one_home lib/release.macos 'published:[ "]' lib tests/unit/releasecut.bats
}

# bats test_tags=treescan
@test "Icd8ca2e: the confirm's reading and the object step's attach of an asset a macos verb attaches are written once each, for the archive and the app's zip" {
  assert_one_home lib/cmd/release:_cut_asset_left 'reading whether [$]tag carries'
  assert_one_home lib/cmd/release:_cut_asset_attach 'reading back whether [$]tag carries|does not read back as carrying'
}

# bats test_tags=treescan
@test "I0a71175: whether a release tag is annotated is asked in release_tag_annotated alone" {
  assert_one_home lib/release.steps:release_tag_annotated 'cat-file -t "?(refs/tags/|[$]ltag)'
}

# bats test_tags=treescan
@test "I819eb96, I77680a5: a '<sha256>  <name>' line is parsed, and its faults worded, in sums_lines alone" {
  # A sha256 followed by its separator, written as a regex: the release's form
  # (\ \ ) and the form cache read for itself ( [ *]).
  assert_one_home lib/helpers:sums_lines '\{64\}\)?(\\ | \[)|is not .<sha256>  <name>.'
}

# bats test_tags=treescan
@test "I72a8056: the cache root's line is read in cache_place alone, and a project's name held to cache_name_problem alone" {
  assert_one_home lib/helpers:cache_place '[$][(]cache_root_resolved'
  # The rule's case pattern: `. | ..` among the names it refuses.
  assert_one_home lib/helpers:cache_name_problem '\| \. \| \.\. \|'
}

# bats test_tags=treescan
@test "Ia243bed: a size is read from du in dir_kib alone" {
  assert_one_home lib/helpers:dir_kib '(^|[^[:alnum:]_])du -s'
}

# bats test_tags=treescan
@test "I3088b56: Developer ID signing, and the hardened-runtime check, are written once each in lib/cmd/macos" {
  assert_one_home lib/cmd/macos:devid_sign '--options runtime'
  assert_one_home lib/cmd/macos:devid_runtime_check '[*]runtime[*]'
}

# bats test_tags=treescan
@test "Ic30218e: macos reads a path key through cfg_macos_path, and words a path it cannot expand in macos_path_stop alone" {
  # macos_path asks lib/config's reader; the place of a value that is no key,
  # a binary's field or a list entry's path, stays macos_path_value's.
  assert_one_home lib/cmd/macos:macos_path 'cfg_macos_path "' lib/cmd/macos
  assert_one_home lib/cmd/macos:macos_path_value 'cfg_macos_path_of ' lib/cmd/macos
  assert_one_home lib/cmd/macos:macos_path_stop 'below /, so it cannot be expanded|which opens with [$]' lib/cmd/macos
}

# bats test_tags=treescan
@test "Ibcc0870: formula.mode's values are listed in lib/config's _DEVBIN_FORMULA_MODES alone" {
  # A test of a value against both modes, or a refusal that names them, is a
  # second list; an arm of the formula's case acts on one mode and is no list.
  assert_one_home 'lib/config:formula_mode_problem' '!= source|!= assets|use source or assets|is not a formula mode'
}

# bats test_tags=treescan
@test "Ib61203f: a config value is judged a yes or a no, or a command line with no words, in cfg_validate alone" {
  # Its classifiers say which keys are such; release's own value check keeps
  # only the rule that a line must not run release.
  assert_one_home lib/config:cfg_validate 'is_(true|false)_word "[$]v"|has_words "[$]v"' lib/config
}

# bats test_tags=treescan
@test "Ie1a6b38: the release seal's cache line is written and read in lib/runlog alone" {
  assert_one_home lib/runlog:seal_cache_keys '[$]1 == head|~ /cache[$]/|[$]\(NF - 2\)'
  assert_one_home lib/runlog:note_cache_key 'note_line "?(cache|[$]_DEVBIN_SEAL_CACHE_WORD)"?[$]'
}

# bats test_tags=treescan
@test "I09aeb97: the project's handlers are tested in project_handler_tier alone, which resolve_handler and project_tier both ask" {
  assert_one_home lib/resolve:project_handler_tier 'is_handler "\$DEVBIN_DIR/cmd/\$'
  assert_one_home lib/resolve:project_handler_tier '\[ -n "\$\(cfg_get "commands\.\$[a-z0-9_]+\.handler"\)" \]'
}

# bats test_tags=treescan
@test "Iaa13da5: the project checks' directory is named in project_checks_dir alone, which check_handlers asks" {
  assert_one_home lib/cmd/doctor:project_checks_dir '%s/cmd/doctor\.d|^[[:space:]]*doctor\.d\)'
}

# bats test_tags=treescan
@test "If0fdff9: help's own arguments are parsed in help_args alone, for a project's help and an install's" {
  assert_one_home lib/help:help_args 'unknown help option'
}

# bats test_tags=treescan
@test "Ifa9b1af: the dispatcher's own words and their summaries are listed in dispatcher_words alone, which the dispatcher and help's Global block both read" {
  assert_one_home lib/resolve:dispatcher_words 'This help, or detail for one command|Print the project version, its commit'
}

# bats test_tags=treescan
@test "I0a1b656: a command's options and its all row are rendered in _print_options alone, for the listing and for a topic with no page" {
  assert_one_home lib/help:_print_options '[[:punct:]]every option above, one pass|opt_meta "\$cmd" "\$opt" (args|summary)'
}

# bats test_tags=treescan
@test "I3713f46: the descent into <base>.d/<word> is made in descend_words alone, for a sub-handler and for a help page" {
  assert_one_home lib/resolve:descend_words '\$[a-z_]+\.d/\$1'
}

# bats test_tags=treescan
@test "Ide32a80: an option or a command switched off is read in option_switched_off and command_switched_off alone, and has options asks command_option_candidates" {
  assert_one_home lib/resolve:option_switched_off 'commands\.\$[a-z0-9_]+\.options\.\$[a-z0-9_]+\.enabled" true\)'
  assert_one_home lib/resolve:command_switched_off 'commands\.\$[a-z0-9_]+\.enabled" true\)'
  # Whether a command has any option is command_option_candidates' answer,
  # never the two lists it joins, asked one after the other.
  local out
  out="$(cd "$DEVBIN_HOME" && LC_ALL=C grep -rnE -- '-n "\$\((builtin_options|cfg_list) [^)]*\)" \] \|\| \[ -n "\$\((builtin_options|cfg_list) ' lib bin/devbin bin/.devbin/cmd)" || true
  [ -z "$out" ] || fail "a command's options are asked for by their two lists, not command_option_candidates:
$out"
}

# bats test_tags=treescan
@test "I66630c8: whether a project enables an opt-in command is read in cfg_command_enabled alone, for the activation rule, the macOS stage and the check of unread release keys" {
  # The key read with no default or with false, whatever tests the word: a read
  # with the default true is a switch-off's (Ide32a80).
  assert_one_home lib/config:cfg_command_enabled 'cfg_get "?commands[.][^". ]+[.]enabled"?( false)?[)]'
}

# bats test_tags=treescan
@test "I685242a: a framework option's summary is a column of _DEVBIN_FRAMEWORK_OPTIONS, and no case names a member again" {
  assert_one_home lib/resolve 'Start the server in IEx rather than plain'
  # A case arm per member was the second list: a member with no arm printed
  # an empty summary and said nothing.
  local out
  out="$(cd "$DEVBIN_HOME" && LC_ALL=C grep -rnE '^[[:space:]]*iex\)' lib bin/devbin bin/.devbin/cmd)" || true
  [ -z "$out" ] || fail "a framework option is named again in a case arm:
$out"
}

# bats test_tags=treescan
@test "Ie8e7bed: the refusal for what this project does not offer is worded in not_available_here alone" {
  assert_one_home lib/resolve:not_available_here '[[:punct:]] is not available here'
  # release's switched-off verb, which named the verb bare before the words
  # (Ie8e7bed's second unit), is the dispatcher's refusal too.
  assert_one_home lib/resolve:not_available_here ' is not available here'
}

# bats test_tags=treescan
@test "Ie1666ab: howto's forms are described on its page alone, and its usage points there" {
  assert_one_home lib/pages/howto.md '[Ll]ist every topic:|[Rr]ead devbin.s own topics alone'
}

# bats test_tags=treescan
@test "Ied21981: a manifest's body is parsed in _two_space_to_tab alone, which lib/tool reads through tool_manifest_entries" {
  # The body's comment lines are dropped here, and the rest read by sums_lines
  # (lib/helpers; issue I77680a5).
  assert_one_home lib/install:_two_space_to_tab '== "#"\*'
}

# bats test_tags=treescan
@test "Iac42b66: the files a publish no longer ships are removed in remove_unshipped alone, for devbin's install and a tool's" {
  assert_one_home lib/install:remove_unshipped 'rmdir -- "\$[a-z_]+/\$dir"'
}

# bats test_tags=treescan
@test "I560f6d5: the refusal for an unset install.prefix is worded in die_install_prefix_unset alone, for devbin and for a project's tool" {
  assert_one_home lib/install:die_install_prefix_unset 'no install prefix is configured'
}

# bats test_tags=treescan
@test "I0602041: upgrade and vendor find and check a project's vendored source in vendored_source_root alone" {
  assert_one_home lib/install:vendored_source_root 'not a devbin source: |there is no vendored runtime at'
}

# bats test_tags=treescan
@test "I20c47e1: a tool's runtime set is read from its declaration in _tool_set_entries alone, which the publish and .devbin-tool both read" {
  assert_one_home lib/tool:_tool_set_entries '"\$\(cfg_tool_files\)"'
}

# bats test_tags=treescan
@test "Ia20e856: install's VENDOR mode copies through publish_install, and the line for a file devbin no longer ships is worded in publish_removed_said alone" {
  assert_one_home lib/install:publish_removed_said 'devbin no longer ships it\)'
  # upgrade copies file by file, past the edits it keeps, so the roots are
  # install's own two files.
  assert_one_home lib/install:publish_install 'copy_vendored ' lib/install lib/cmd/install
}

# bats test_tags=treescan
@test "I864d4b7: the words for manifest_check's states are written in _manifest_state_said alone, for the project and an opt or brew tree" {
  assert_one_home lib/cmd/doctor:_manifest_state_said '(edited|missing|unreadable): +(%s|\$rel)'
}

# bats test_tags=treescan
@test "Iaacd0f6: a profile's domains are walked in infra_domain_pairs alone, which the validator and infra show both read" {
  assert_one_home lib/infra:infra_domain_pairs '\$\(cfg_list domains\)'
}

# bats test_tags=treescan
@test "Id9803f7: an infra profile is loaded and validated in infra_load_profile alone, which infra, infra profiles and infra init each call" {
  assert_one_home lib/infra:infra_load_profile '_DEVBIN_INFRA_FILE='
}

# bats test_tags=treescan
@test "I7f15948: the name shown for an infra profile with none is given by infra_profile_name alone, for show and check" {
  assert_one_home lib/infra:infra_profile_name '\(unnamed\)'
}

# bats test_tags=treescan
@test "Ic794f81: the files an infra profile is searched for are listed by infra_profile_candidates alone, which the search walks and a miss prints" {
  assert_one_home lib/infra:infra_profile_candidates '\{PROJECT_ROOT:-\.\}/infra\.yaml'
}

# bats test_tags=treescan
@test "Ie20bc4c: a DMARC report's container magic is held in _dmarc_container alone, which the unpacker and the report test both ask" {
  assert_one_home lib/cmd/infra.d/mail.d/dmarc:_dmarc_container '504b|1f8b'
}

# bats test_tags=treescan
@test "Ifed08fd: a dotted key is rendered as nested YAML in _infra_init_emit_awk alone, for infra init's defaults and each domain" {
  assert_one_home lib/infra.init:_infra_init_emit_awk 'index\(top, "\."\)'
}

# bats test_tags=treescan
@test "I4cb7845: a path is made relative to the project root in path_shown alone" {
  assert_one_home lib/helpers:path_shown '#"\$PROJECT_ROOT"/\}'
}

# bats test_tags=treescan
@test "I8bff6c2: this project's config is loaded in cfg_load_project alone, by the dispatcher and each handler" {
  assert_one_home lib/config:cfg_load_project 'cfg_load "\$(\{DEVBIN_DIR|DEVBIN_DIR/|cfg"|file")'
}

# bats test_tags=treescan
@test "I4168a90: the refusal of an unbuilt verb is worded in report_not_yet alone, and the scaffolded handler calls not_yet" {
  # A line that ends a refusal's format string with "not built yet" or "not
  # implemented yet" is the stub's words. A printf whose words are a status in
  # a table, or a sentence that goes on, is no copy.
  assert_one_home lib/helpers:report_not_yet 'not (built|implemented) yet[.]?\\n'
  grep -qE '^  not_yet "\{\{NAME\}\}" ' "$DEVBIN_HOME/lib/tmpl/handler" ||
    fail "lib/tmpl/handler does not refuse through not_yet"
}

# bats test_tags=treescan
@test "I23f94d4: whether a path in cmd/ is a handler is asked of is_handler alone, so a directory is never taken for one" {
  # is_handler's own test ends its line; -x on a path under cmd/ anywhere else
  # is a second test, and -x is true for a directory.
  assert_one_home lib/helpers:is_handler '\[ -x "\$(1" \]$|[{]?[A-Za-z_]+[}]?/cmd/)'
}

# bats test_tags=treescan
@test "Id7232c1: this project's config path is written in config_path alone, and a message names it through config_shown" {
  # DEVBIN_DIR, with or without a default, then /config.yaml, or a shown form
  # of DEVBIN_DIR with /config.yaml after it: a second spelling of the path.
  assert_one_home lib/helpers:config_path 'DEVBIN_DIR(:[-?][^}]*)?[}]?"?/config\.yaml|_shown( "\$DEVBIN_DIR")?\)/config\.yaml'
}

# bats test_tags=treescan
@test "I985f69a: devbin's manifest's file name is written in lib/helpers alone, in DEVBIN_MANIFEST_REL" {
  # The name closing a quoted path; the pages name it in backticks, to a reader.
  assert_one_home lib/helpers 'manifest\.sha256"'
}

# bats test_tags=treescan
@test "Ibdb44a3: whether a set of paths differs from HEAD is asked of paths_status alone, by the dev line, the publish gate, a tool's build and a cache key" {
  # A plain status, with or without its untracked rule, then its pathspecs:
  # each reader once spelled its own. The four readers' files are the roots;
  # other status readers ask other questions (release, fullcycle, formula).
  assert_one_home lib/helpers:paths_status 'status --porcelain(=v1)? (--untracked-files=all )?--( |$)' \
    lib/helpers lib/install lib/tool lib/cmd/cache
  # The dev line asks the seam's question, as the stamp does.
  assert_one_home lib/helpers:devbin_tree_line 'seam_git_state "\$root" bin/devbin lib' lib/helpers
}

# bats test_tags=treescan
@test "If2b6e1b: a T4 line's commit field is read in tool_line_parse alone, so doctor asks tool_line_unknown_dev and spells no glob of the line" {
  assert_one_home lib/helpers:tool_line_parse '\(dev, unknown\)|[{]12[}][|]unknown'
}

# bats test_tags=treescan
@test "Ic64d464: the trees every cargo walk prunes are named in lib/helpers alone, and fullcycle's message reads them from there" {
  # Two of the names side by side, as a list, a sentence or a page writes them.
  assert_one_home lib/helpers 'deps(/`?,? `?| )_build'
}

# bats test_tags=treescan
@test "I234e19f: whether an input path has an object at a commit is asked in paths_at_commit alone, for the cache key and doctor" {
  assert_one_home lib/helpers:paths_at_commit 'rev-parse -q --verify "[^"]*:\$p"'
}

# bats test_tags=treescan
@test "I1d15819: T2's refusals of a keg and of an existing install are worded in tool_managed_refusal and tool_installed_refusal alone, for devbin and a tool" {
  assert_one_home lib/helpers:tool_managed_refusal 'replaces it whole at each version'
  # A publish's refusal names the prefix alone; vendor mode's names the runtime
  # under a project, with its own remedies, and is not T2's.
  assert_one_home lib/helpers:tool_installed_refusal 'is already (installed|published) at \$[[:alnum:]_]+"$'
}

# bats test_tags=treescan
@test "I4dbfe53: a manifest's header line is written in manifest_header_line alone, for devbin's manifest, a tool's and the keg's the formula writes" {
  # A quoted `# <key>: ` that opens a header line, in a format or as a literal.
  assert_one_home lib/helpers:manifest_header_line "'[^']*\"?# (%s|devbin_version|kind|tool|version|source|source_commit|source_tree|managed_by|line|ancestry): "
}

# bats test_tags=treescan
@test "Ia5e185f: the version file's default is read in project_version_file alone, and cfg_version_from takes it from DEVBIN_VERSION_FILE_DEFAULT" {
  # A fallback for the exported file, or the key's default written as a word.
  assert_one_home lib/helpers:project_version_file 'DEVBIN_VERSION_FILE:-|version_from VERSION$'
}

# bats test_tags=treescan
@test "I4126128: the switch's report, its shadow refusal, its refusals at a link's place and use brew's refusal are worded in lib/helpers alone, for devbin and a tool" {
  assert_one_home lib/helpers 'use: the link %s names|use: no link|removes nothing: no Homebrew|and it stays pointed, but a login shell|so it is no choice [^ ]+ use made|so use brew leaves it'
}
