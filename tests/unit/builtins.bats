#!/usr/bin/env bats
# builtins.bats - lib/builtins and the built-in gate commands (WP-08)
#
# The CATALOGUE is one table. It replaced two placeholder tables in lib/resolve,
# and the value of having moved them is lost the moment a copy comes back, so
# there is a test that greps for one.
#
# The TIERS are a claim about the corpus, not a preference:
# `build` ships no option set because the four source projects have four
# disjoint target lists. A later edit adding `build cli|daemon|native` because
# one project has them would impose that project's shape on the rest, so that
# too is a test rather than a comment.

load "../lib/test_helper"

setup() {
  devbin_setup
  export PROJECT_ROOT="$DEVBIN_TEST_TMPDIR"
  # shellcheck source=lib/helpers
  . "$DEVBIN_LIB_DIR/helpers"
  # shellcheck source=lib/builtins
  . "$DEVBIN_LIB_DIR/builtins"
  init_colors off
}
teardown() { devbin_teardown; }


# ============================================================================
# THE CATALOGUE IS ONE TABLE
# ============================================================================

@test "lib/resolve keeps no copy of the built-in tables" {
  # They were moved here by WP-08, not copied. Two tables describing the same
  # built-ins drift the moment one gains an entry.
  run grep -nE '_DEVBIN_BUILTIN_(LANGS|COMMANDS|OPTIONS|CATALOGUE)=' "$DEVBIN_LIB_DIR/resolve"
  assert_failure
}

@test "I34da311: is_gate_command holds exactly the built-in commands whose lib/cmd handler runs run_builtin_gate" {
  # The dispatcher asks is_gate_command to export a gate's active options and
  # to answer its -h and --help, so a gate handler it does not know misses both.
  local f cmd
  local -a handlers=() gates=()
  for f in "$DEVBIN_LIB_DIR"/cmd/*; do
    [ -f "$f" ] || continue
    cmd="$(sed -n -E 's/^run_builtin_gate ([a-z][a-z0-9-]*)( .*)?$/\1/p' "$f")"
    [ -n "$cmd" ] || continue
    [ "$cmd" = "${f##*/}" ] || fail "lib/cmd/${f##*/} runs run_builtin_gate for $cmd"
    handlers+=("$cmd")
  done
  for cmd in $_DEVBIN_BUILTIN_COMMANDS; do
    if is_gate_command "$cmd"; then gates+=("$cmd"); fi
  done
  [ "${#handlers[@]}" -gt 0 ] || fail "no lib/cmd handler runs run_builtin_gate"
  [ "$(printf '%s\n' "${gates[@]}" | sort)" = "$(printf '%s\n' "${handlers[@]}" | sort)" ] ||
    fail "is_gate_command holds '${gates[*]}', but the handlers that run run_builtin_gate are '${handlers[*]}'"
}

@test "the catalogue answers every field for a tier-2 option" {
  [ "$(builtin_option_lang check compile)" = "elixir" ]
  [ "$(builtin_option_grammar check compile)" = "mix" ]
  [ "$(builtin_option_suffix check compile)" = "COMPILE" ]
  [ "$(builtin_option_run check compile)" = "mix compile --warnings-as-errors --force" ]
  [ "$(builtin_option_summary check compile)" = "Compile with warnings as errors" ]
}

@test "a command line keeps its flags intact, including a bare --" {
  # The run field is everything between the suffix and the ` | `, so a command
  # containing `--` or multiple flags must survive whole.
  [ "$(builtin_option_run check clippy)" = "cargo clippy --all-targets -- -D warnings" ]
  [ "$(builtin_option_run db seed)" = "mix run priv/repo/seeds.exs" ]
}

@test "a tier-1 option reports @builtin rather than a command line" {
  [ "$(builtin_option_run check toolchain)" = "@builtin" ]
  [ "$(builtin_option_run check critic)" = "@builtin" ]
  # It still carries the rest of its metadata.
  [ "$(builtin_option_suffix check toolchain)" = "TOOLCHAIN" ]
  [ -n "$(builtin_option_summary check toolchain)" ]
}

@test "an option the catalogue does not have returns non-zero from every accessor" {
  run builtin_option_run check nosuch
  assert_failure
  run builtin_option_lang check nosuch
  assert_failure
  run builtin_option_summary nosuch nosuch
  assert_failure
}

@test "builtin_options_for lists a command's options in catalogue order" {
  run builtin_options_for check
  assert_success
  assert_output "compile
format
deps
clippy
autotests
targetdir
toolchain
critic"
}

@test "is_builtin_command and builtin_commands agree" {
  is_builtin_command check
  is_builtin_command server
  run is_builtin_command nosuchcommand
  assert_failure
  run builtin_commands
  assert_output_contains "check"
  assert_output_contains "version"
}

# ============================================================================
# THE TIERS
# ============================================================================

@test "build ships NO option set (tier 4)" {
  # Universal in name only: one project has cli|deploy|grammar, a second has
  # cli|daemon|native|app|assets, a third has release|assets|deploy|clean, a fourth
  # has none. The intersection is empty, so shipping any of them would impose
  # one project's shape on the other three.
  is_builtin_command build
  run builtin_options_for build
  assert_success
  assert_output ""
}

@test "check.parity is deliberately absent from the catalogue" {
  # Two of four projects, two bespoke implementations sharing only a name.
  run builtin_option_run check parity
  assert_failure
}

@test "every catalogue option names a grammar devbin actually ships" {
  # A typo here would seal every red run of that gate with the fallback grammar
  # and a warning nobody reads.
  # shellcheck source=lib/runlog
  . "$DEVBIN_LIB_DIR/runlog"
  known="$(grammar_names)"
  # Every command in the catalog, read from it: a hand list here once named
  # four and missed the clean, deps and docs options (issue Ie5a529a).
  for cmd in $(builtin_commands); do
    while IFS= read -r opt; do
      [ -n "$opt" ] || continue
      g="$(builtin_option_grammar "$cmd" "$opt")"
      case "
$known
" in
        *"
$g
"*) ;;
        *)
          fail "$cmd.$opt names grammar '$g', which devbin does not ship"
          return 1
          ;;
      esac
    done <<EOF
$(builtin_options_for "$cmd")
EOF
  done
}

@test "every @builtin row in the catalogue has something implementing it" {
  # A catalogue entry marked @builtin with nothing behind it is a devbin
  # packaging error that would only surface when someone ran it.
  #
  # This SCANS the table rather than checking a hard-coded pair, because the
  # hard-coded version could not catch the thing it exists to catch: a new
  # @builtin row added with no implementation. What @builtin resolves to depends
  # on the row kind -- an option row names a function, a command row names the
  # handler file itself.
  #
  # EVERY FIELD, AND A COUNT OF WHAT IT CHECKED (issue 0138). It read too few from
  # when the catalogue gained its group column until 0138: the group
  # landed in the command line, no row ever read as @builtin, and the arm checked
  # nothing -- a planted row with nothing behind it passed. The count below,
  # taken a second way, is what fails if a column moves again.
  local name lang grammar suffix group rest run bad="" cmd opt checked=0 expected
  while read -r name lang grammar suffix group rest; do
    [ -n "$name" ] || continue
    run="${rest%% | *}"
    [ "$run" = "@builtin" ] || continue
    checked=$((checked + 1))
    case "$name" in
      *.*)
        cmd="${name%%.*}"
        opt="${name#*.}"
        grep -q "^builtin_${cmd}_${opt}()" "$DEVBIN_LIB_DIR/cmd/$cmd" 2>/dev/null ||
          bad="$bad $name(no builtin_${cmd}_${opt} in lib/cmd/$cmd)"
        ;;
      *)
        [ -x "$DEVBIN_LIB_DIR/cmd/$name" ] ||
          bad="$bad $name(no executable lib/cmd/$name)"
        ;;
    esac
  done <<EOF
$_DEVBIN_BUILTIN_CATALOGUE
EOF
  # THE DENOMINATOR, counted without the column parse: every row whose command
  # line is the literal @builtin. grep -c exits 1 on a count of zero, which the
  # floor reports; any other failure leaves $expected empty and fails here.
  expected="$(printf '%s\n' "$_DEVBIN_BUILTIN_CATALOGUE" | grep -c ' @builtin | ')" || [ "$expected" = 0 ]
  [ "$expected" -gt 0 ] || fail "the catalogue holds no @builtin row -- the count is broken, not the catalogue"
  [ "$checked" -eq "$expected" ] ||
    fail "checked $checked @builtin rows, and the catalogue holds $expected -- the row parse no longer matches the table"
  [ -z "$bad" ] || fail "@builtin rows with nothing behind them:$bad"
}

@test "the catalogue's side tables name only what the catalogue has, and answer for it (0132, 0156, If738d64)" {
  # They sit BESIDE the table, keyed by name, so a renamed row would leave an
  # entry naming nothing and the default or the refusal would silently stop
  # applying. Each entry is held to a real row here.
  local e name rest n=0 bad=""
  [ -n "$_DEVBIN_BUILTIN_NOT_IN_ALL" ] || fail "no option is outside all -- this arm would check nothing"
  [ -n "$_DEVBIN_BUILTIN_TAKES_NO_ARGS" ] || fail "no option takes no arguments -- this arm would check nothing"
  for e in $_DEVBIN_BUILTIN_NOT_IN_ALL $_DEVBIN_BUILTIN_TAKES_NO_ARGS; do
    case "$e" in
      ?*.?*) builtin_option_run "${e%%.*}" "${e#*.}" >/dev/null || bad="$bad $e(no option row)" ;;
      *) bad="$bad $e(not <command>.<option>)" ;;
    esac
  done
  while read -r name rest; do
    [ -n "$name" ] || continue
    n=$((n + 1))
    is_builtin_command "$name" || bad="$bad $name(no command row)"
  done <<EOF
$_DEVBIN_BUILTIN_REFUSALS
EOF
  [ "$n" -gt 0 ] || fail "no command refuses an environment -- this arm would check nothing"
  # And the needs table (issue 0156): each entry is <command>.<option> <path>,
  # and names a real option row.
  local key need m=0
  while read -r key need; do
    [ -n "$key" ] || continue
    m=$((m + 1))
    [ -n "$need" ] || bad="$bad $key(needs nothing named)"
    case "$key" in
      ?*.?*) builtin_option_run "${key%%.*}" "${key#*.}" >/dev/null || bad="$bad $key(no option row)" ;;
      *) bad="$bad $key(not <command>.<option>)" ;;
    esac
  done <<EOF
$_DEVBIN_BUILTIN_NEEDS
EOF
  [ "$m" -gt 0 ] || fail "no option needs anything in the tree -- this arm would check nothing"
  [ -z "$bad" ] || fail "side-table entries naming nothing in the catalogue:$bad"
  [ "$(builtin_option_needs check critic)" = intent ] || fail "check critic needs '$(builtin_option_needs check critic)'"
  [ -z "$(builtin_option_needs check format)" ] || fail "check format needs '$(builtin_option_needs check format)'"
  # And the readers answer for them: reset outside all, its siblings and an
  # option devbin does not ship inside it; db's refusal row, and none for test.
  [ "$(builtin_option_in_all db reset)" = false ] || fail "db reset is not outside all"
  [ "$(builtin_option_in_all db setup)" = true ] || fail "db setup is outside all"
  [ "$(builtin_option_in_all build cli)" = true ] || fail "an option devbin does not ship is outside all"
  [ "$(builtin_env_refusal db | cut -f1,2)" = "$(printf 'MIX_ENV\tprod')" ] || fail "db's refusal row reads $(builtin_env_refusal db)"
  ! builtin_env_refusal test >/dev/null || fail "test refuses an environment it was never given"
}

# ============================================================================
# THE BUILT-IN GATES, END TO END
# ============================================================================

@test "a built-in gate runs its catalogue command line and seals" {
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
  )"
  mkdir -p "$proj/tests"
  printf '@test "fine" { true; }\n' >"$proj/tests/demo.bats"
  run_in_project "$proj" test shell
  assert_success
  # It ran bats, from the catalogue, with nothing declared in config.
  assert_output_contains "ok 1 fine"
  assert_output_contains "verdict:"
  assert_file_empty "$proj/tmp/test/LATEST_SHELL.errors"
}

@test "a failing built-in gate seals red with the right grammar" {
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
  )"
  mkdir -p "$proj/tests"
  printf '@test "broken" { false; }\n' >"$proj/tests/demo.bats"
  run_in_project "$proj" test shell
  assert_failure
  seal="$proj/tmp/test/LATEST_SHELL.errors"
  [ -s "$seal" ]
  # The shell grammar picked the TAP failure out, rather than falling to a tail.
  assert_file_contains "$seal" "not ok 1 broken"
  refute_file_contains "$seal" "log tail"
}

# THE SHELL OPTION RUNS IN TWO LANES through the core's lanes runner (0339):
# the untagged tests N at a time, then the one tagged serial. The test lines
# are printf ARGUMENTS, never lines of their own: bats reads a line of this
# file that starts `@test` or `# bats` as its own, heredocs included. The
# counts are read off the fixture's files, and the variables an outer run sets
# for the lanes are cleared, as testhandler.bats's lanes_run clears them.
@test "test shell runs a shell project's tests/ in two lanes through the core's runner, whichever directory it is run from (0339)" {
  require_command parallel "no GNU parallel on this runner"
  local proj all serial jobs=2
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
  )"
  mkdir -p "$proj/tests"
  printf '%s\n' '@test "a one" { true; }' '@test "a two" { true; }' >"$proj/tests/a.bats"
  printf '%s\n' '@test "b plain" { true; }' '# bats test_tags=serial' '@test "b serial" { true; }' >"$proj/tests/b.bats"
  all="$(cat "$proj"/tests/*.bats | grep -c '^@test ')" || fail "the fixture's tests could not be counted"
  serial="$(cat "$proj"/tests/*.bats | grep -c '^# bats test_tags=serial$')" || fail "the fixture holds no serial test"
  # Run from inside tests/, where a relative tests/ names nothing: the runner is
  # handed the project's tests/ whole, so where a run starts cannot change what
  # it finds.
  run env -u DEVBIN_JOBS -u BATS_PARALLEL_BINARY_NAME -u BATS_NUMBER_OF_PARALLEL_JOBS DEVBIN_TEST_JOBS="$jobs" \
    bash -c 'cd "$1/tests" && "$1/bin/devbin" test shell </dev/null' _ "$proj"
  assert_success
  assert_output_contains "lanes: two. First $jobs tests at a time under GNU parallel"
  assert_output_contains "lanes: the serial lane, $serial test(s), one at a time"
  grep -qE "^lanes: $((all - serial)) test\\(s\\) ran in parallel and $serial serially, all $all that bats counts in /.*/tests, each once\$" <<<"$output" ||
    fail "the lanes did not run every test of the project's tests/, each once: $output"
  assert_file_empty "$proj/tmp/test/LATEST_SHELL.errors"
}

# A SHELL PROJECT'S SUITE RUNS IN SHARDS TOO (issue 0357): DEVBIN_TEST_SHARD
# reaches the core's lanes runner through `test shell`, which runs the i-th
# shard of tests/ alone, by tests/.lanes-weights where the project keeps one
# and by test count where it does not, as here. The shards between them run
# every file of tests/ once.
@test "0357-2: test shell under DEVBIN_TEST_SHARD runs one shard of a shell project's tests/, and its shards run every file once between them" {
  require_command parallel "no GNU parallel on this runner"
  local proj shards=2 i got all="" want
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
  )"
  mkdir -p "$proj/tests"
  printf '%s\n' '@test "a one" { true; }' '@test "a two" { true; }' >"$proj/tests/a.bats"
  printf '%s\n' '@test "b plain" { true; }' '# bats test_tags=serial' '@test "b serial" { true; }' >"$proj/tests/b.bats"
  printf '%s\n' '@test "c one" { true; }' >"$proj/tests/c.bats"
  for ((i = 1; i <= shards; i++)); do
    run env -u DEVBIN_JOBS -u BATS_PARALLEL_BINARY_NAME -u BATS_NUMBER_OF_PARALLEL_JOBS DEVBIN_TEST_JOBS=2 DEVBIN_TEST_SHARD="$i/$shards" \
      bash -c 'cd "$1" && ./bin/devbin test shell </dev/null' _ "$proj"
    assert_success
    got="$(sed -n "s/^lanes: shard $i of $shards runs: //p" <<<"$output")"
    [ -n "$got" ] || fail "shard $i of $shards does not name the files it runs: $output"
    grep -qE "^lanes: [0-9]+ test\\(s\\) ran in parallel and [0-9]+ serially, all [0-9]+ that bats counts in shard $i of $shards of /.*/tests, each once\$" <<<"$output" ||
      fail "shard $i of $shards did not run its own files, each test once: $output"
    all+="$got "
  done
  want="$(cd "$proj/tests" && printf '%s\n' *.bats | LC_ALL=C sort)"
  [ "$(tr ' ' '\n' <<<"$all" | grep . | LC_ALL=C sort)" = "$want" ] ||
    fail "the shards did not run every file of tests/ once between them: they ran '$all'"
}

# A PROJECT'S OWN RUNNER CALLS THE CORE'S LANES RUNNER (0339), as one declared
# as the shell option's run: line does: it drops PROJECT_ROOT, as a runner
# that decides its suite's environment may, exports what its suite needs, and
# hands the lanes runner its directory whole, from $PWD, the project root
# devbin runs a run: line at. A test in each lane reads what it exported.
@test "a project's own runner calls the core's lanes runner by DEVBIN_LIB, with PROJECT_ROOT unset, and both lanes see what it exports (0339)" {
  require_command parallel "no GNU parallel on this runner"
  local proj all serial jobs=2
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
commands:
  test:
    options:
      shell:
        run: tests/run.sh
YAML
  )"
  mkdir -p "$proj/tests/unit"
  printf '%s\n' '#!/usr/bin/env bash' 'set -euo pipefail' 'unset PROJECT_ROOT' 'export DEMO_SUITE_MARK=from-the-runner' \
    'exec "$DEVBIN_LIB/bats-lanes" "$PWD/tests/unit"' >"$proj/tests/run.sh"
  chmod +x "$proj/tests/run.sh"
  printf '%s\n' '@test "a reads the mark" { [ "$DEMO_SUITE_MARK" = from-the-runner ]; }' >"$proj/tests/unit/a.bats"
  printf '%s\n' '# bats test_tags=serial' '@test "b reads the mark" { [ "$DEMO_SUITE_MARK" = from-the-runner ]; }' >"$proj/tests/unit/b.bats"
  all="$(cat "$proj"/tests/unit/*.bats | grep -c '^@test ')" || fail "the fixture's tests could not be counted"
  serial="$(cat "$proj"/tests/unit/*.bats | grep -c '^# bats test_tags=serial$')" || fail "the fixture holds no serial test"
  run env -u DEVBIN_JOBS -u BATS_PARALLEL_BINARY_NAME -u BATS_NUMBER_OF_PARALLEL_JOBS DEVBIN_TEST_JOBS="$jobs" \
    bash -c 'cd "$1" && ./bin/devbin test shell </dev/null' _ "$proj"
  assert_success
  assert_output_contains "lanes: two. First $jobs tests at a time under GNU parallel"
  grep -qE "^lanes: $((all - serial)) test\\(s\\) ran in parallel and $serial serially, all $all that bats counts in /.*/tests/unit, each once\$" <<<"$output" ||
    fail "the runner's lanes did not run every test, each once: $output"
}

@test "config overrides a built-in option's command line" {
  # The tier-2 shape: devbin knows the option, the project says how to run
  # it here, and no script is written either way.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
commands:
  test:
    options:
      shell:
        summary: our own runner
        run: echo ran-the-override
YAML
  )"
  run_in_project "$proj" test shell
  assert_success
  assert_output_contains "ran-the-override"
}

@test "an unknown option of a built-in command is refused by name" {
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
  )"
  run_in_project "$proj" test nosuchgate
  assert_failure
  assert_output_contains "nosuchgate"
}

@test "a built-in gate command with no option prints its usage" {
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
  )"
  run_in_project "$proj" test
  # Exit 1, not 0: naming no gate is a usage error, and a gate command that
  # exits 0 having run nothing is a false green. Asking with `--help` succeeds.
  assert_exit_code 1
  assert_output_contains "usage:"
  assert_output_contains "shell"
}

@test "built-in commands are discoverable in help with an empty config" {
  # The gap this closed: `devbin test shell` worked while `devbin help` printed
  # nothing at all, because known_commands only ever looked at config and the
  # project's own cmd/ directory. Help disagreeing with what dispatches is the
  # drift this design exists to remove.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
  )"
  run_in_project "$proj" help
  assert_success
  assert_output_contains "check"
  assert_output_contains "test"
  assert_output_contains "shell"
  assert_output_contains "BATS suites"
}

@test "help scopes the built-in surface to the declared languages" {
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - rust
YAML
  )"
  run_in_project "$proj" help
  assert_success
  assert_output_contains "clippy"
  assert_output_contains "Cargo suites"
  # No Elixir gates, and no db/fmt-elixir surface, in a Rust-only project.
  refute_output_contains "ExUnit"
  refute_output_contains "credo"
  refute_output_contains "Run pending migrations"
}

@test "a project handler still displaces the whole built-in option set" {
  # AC-04.4 has to keep holding now that the built-ins are real.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
  )"
  create_test_command "$proj" test >/dev/null
  run_in_project "$proj" test shell
  assert_success
  assert_output "ran:test args:shell"
  refute_output_contains "verdict:"
}

# ============================================================================
# ONE RIG: A DECLARED GATE SEALS LIKE A SHIPPED ONE
# ============================================================================

@test "a declared option with log: seals through the same runner as a built-in" {
  # The rig is generic; only the TARGETS are per-project. Before this, a shipped
  # option sealed and a declared one ran bare -- the same surface with different
  # guarantees, and no artifact from the half a project actually configures.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
commands:
  build:
    summary: Build targets
    options:
      cli:
        summary: the CLI crate
        run: echo building-cli
        log: true
      assets:
        summary: static assets
        run: echo building-assets
        log: ASSETS
YAML
  )"
  run_in_project "$proj" build all
  assert_success
  assert_output_contains "building-cli"
  assert_output_contains "building-assets"
  assert_output_contains "verdict:"
  # `log: true` names the pair after the option; an explicit value is taken as
  # given.
  assert_file_empty "$proj/tmp/build/LATEST_CLI.errors"
  assert_file_empty "$proj/tmp/build/LATEST_ASSETS.errors"
}

@test "a config run: override of a catalogue gate keeps its seal and its grammar" {
  # Overriding a catalogue option's COMMAND LINE does not change what the option
  # IS. `test.swift` is a catalogue gate -- suffix SWIFT, grammar xcodebuild --
  # and a project pointing it at its own .xcodeproj has not asked to stop
  # sealing. It used to: run_option read `log:` and `grammar:` from config
  # alone, with no fall back to the row, so an override silent about both
  # silently demoted a sealed gate to a bare exec.
  #
  # Found at ST0002 WP-08, on the first project to arm swift.
  # `test swift` ran, xcodebuild printed ** TEST FAILED **, and NO verdict file
  # was written -- not an empty .errors meaning green, but no seal to read at
  # all. Under "read the seal, never the exit code" that is the one failure the
  # doctrine cannot survive, and the exit code being right is what makes it
  # invisible.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - swift
commands:
  test:
    options:
      swift:
        run: ./fake-xcodebuild
YAML
  )"
  printf '#!/bin/sh\necho "** TEST FAILED **"\nexit 1\n' >"$proj/fake-xcodebuild"
  chmod +x "$proj/fake-xcodebuild"

  run_in_project "$proj" test swift
  assert_failure
  assert_output_contains "verdict:"
  assert_file_exists "$proj/tmp/test/LATEST_SWIFT.errors"
  # WHAT THE SEAL HOLDS IS THE GRAMMAR'S EVIDENCE. Under the inherited
  # xcodebuild grammar `** TEST FAILED **` is extracted and is the whole seal;
  # under the generic default it matches nothing and the seal becomes the
  # log-tail fallback. This pair is what tells the two apart. It replaced
  # `refute_file_contains ... "^$"`, which grep -F reads as the literal
  # characters `^$`, so that line could never fail (0065).
  assert_file_contains "$proj/tmp/test/LATEST_SWIFT.errors" "** TEST FAILED **"
  refute_file_contains "$proj/tmp/test/LATEST_SWIFT.errors" "no parseable failure blocks"
}

# _swift_override_with_log <name> <log value> -- a project overriding the
# catalogue gate test.swift's command line, with `log:` written verbatim, and a
# stand-in tool that succeeds. Prints the project path. Every step returns on
# failure because callers run this inside `$(...)`, where errexit does not
# reach, and a half-built fixture would surface as a baffling assertion later.
_swift_override_with_log() {
  local proj
  proj="$(printf 'project:\n  name: %s\n  languages:\n    - swift\ncommands:\n  test:\n    options:\n      swift:\n        run: ./fake-xcodebuild\n        log: %s\n' "$1" "$2" | mkproj "$1")" || return 1
  printf '#!/bin/sh\necho "fake-xcodebuild ran"\n' >"$proj/fake-xcodebuild" || return 1
  chmod +x "$proj/fake-xcodebuild" || return 1
  printf '%s\n' "$proj"
}

@test "a project-side log: - declines the seal a catalogue gate would otherwise inherit" {
  # Issue 0065. The fallback above exists for an override that is SILENT about
  # `log:`. A project writing the sentinel is not silent, it is declining -- and
  # the `-` mapping sat inside the fallback, so it applied only to the
  # catalogue's own value. The project's `-` skipped the fallback and sealed the
  # gate under the suffix `-`. A four-value sweep in one consumer (absent, false, "",
  # "-") found every one wrapping, so the wrapper could not be declined at all.
  proj="$(_swift_override_with_log demo '"-"')"
  run_in_project "$proj" test swift
  assert_success
  refute_output_contains "verdict:"
  assert_directory_not_exists "$proj/tmp"
  assert_output "fake-xcodebuild ran"
}

@test "log: false, no and 0 decline a catalogue gate's seal exactly as - does" {
  # The spellings devbin already reads as false for `enabled:`. `true`, `yes`
  # and `1` already mean "seal it, named after the option" (gate_log_suffix), so
  # leaving their negations to seal under a suffix called `false` was the same
  # defect as `-` with a different word.
  # Each spelling is held to everything the `-` arm asserts, so "exactly as -
  # does" is a claim the test checks rather than a name it wears: a regression
  # that declined by not running the tool at all fails the last line.
  proj="$(_swift_override_with_log demofalse false)"
  run_in_project "$proj" test swift
  assert_success
  refute_output_contains "verdict:"
  assert_directory_not_exists "$proj/tmp"
  assert_output "fake-xcodebuild ran"

  proj="$(_swift_override_with_log demono no)"
  run_in_project "$proj" test swift
  assert_success
  refute_output_contains "verdict:"
  assert_directory_not_exists "$proj/tmp"
  assert_output "fake-xcodebuild ran"

  proj="$(_swift_override_with_log demozero 0)"
  run_in_project "$proj" test swift
  assert_success
  refute_output_contains "verdict:"
  assert_directory_not_exists "$proj/tmp"
  assert_output "fake-xcodebuild ran"
}

@test "an EMPTY log: is not a decline, so an override still inherits the catalogue's seal" {
  # The control for the arms above, and the half 0065 says is deliberate: a
  # project overriding a gate's run: without saying anything about sealing must
  # not silently stop sealing. An empty value says nothing.
  proj="$(_swift_override_with_log demoempty '""')"
  run_in_project "$proj" test swift
  assert_success
  assert_output_contains "verdict:"
  assert_file_exists "$proj/tmp/test/LATEST_SWIFT.errors"
  assert_file_empty "$proj/tmp/test/LATEST_SWIFT.errors"
}

@test "a command-level log: - runs the command bare rather than sealing it under the suffix -" {
  # The same sentinel one level up. A command-level `log:` has no catalogue
  # fallback, so here the defect was only the suffix: `-` sealed a gate named
  # `-`. One resolver answers what a declared `log:` means at both levels.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
commands:
  greet:
    summary: say hello
    run: echo hello
    log: "-"
YAML
  )"
  run_in_project "$proj" greet
  assert_success
  refute_output_contains "verdict:"
  assert_directory_not_exists "$proj/tmp"
  assert_output "hello"
}

@test "0066: an option's declared grammar: - seals with the generic grammar, not a grammar named -" {
  # `-` means "no default" everywhere devbin reads it. Until 0066 run_option
  # honoured it only on the catalogue's value, so a project writing it got
  # `unknown grammar '-'` -- 0065's scoping mistake on the next key over.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
commands:
  gate:
    summary: gates
    options:
      one:
        summary: a sealed gate
        run: echo ok
        log: true
        grammar: "-"
YAML
  )"
  run_in_project "$proj" gate one
  assert_success
  assert_output_contains "verdict:"
  refute_output_contains "unknown grammar"
}

@test "0066: a command-level grammar: - seals with the generic grammar too" {
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
commands:
  greet:
    summary: say hello
    run: echo hello
    log: true
    grammar: "-"
YAML
  )"
  run_in_project "$proj" greet
  assert_success
  assert_output_contains "verdict:"
  refute_output_contains "unknown grammar"
}

@test "0066: gate_grammar reads empty and - as generic, and passes every name through" {
  # The one resolver, used by run_option, run_command and the catalogue gate
  # path alike. Pure, so the gatecmd path -- where no row carries `-` today --
  # is held here rather than by a fixture catalogue.
  # shellcheck source=lib/runlog
  . "$DEVBIN_LIB_DIR/runlog"
  [ "$(gate_grammar "")" = generic ] || fail "empty reads '$(gate_grammar "")'"
  [ "$(gate_grammar -)" = generic ] || fail "- reads '$(gate_grammar -)'"
  [ "$(gate_grammar mix)" = mix ] || fail "mix reads '$(gate_grammar mix)'"
  [ "$(gate_grammar --)" = -- ] || fail "-- reads '$(gate_grammar --)'"
}

@test "0066: lib/builtins REFUSES to load without lib/helpers, rather than misreading its own -" {
  # Without is_no_default, `! is_no_default` turns "command not found" into
  # success, and builtin_has_default_run claimed a command line for `build`,
  # whose row has none -- with no message.
  run bash -c ". '$DEVBIN_LIB_DIR/builtins' && builtin_has_default_run build"
  assert_failure
  assert_output_contains "source lib/helpers first"
  run bash -c ". '$DEVBIN_LIB_DIR/helpers'; . '$DEVBIN_LIB_DIR/builtins' && builtin_has_default_run build"
  assert_failure
  refute_output_contains "source lib/helpers first"
  run bash -c ". '$DEVBIN_LIB_DIR/helpers'; . '$DEVBIN_LIB_DIR/builtins' && builtin_has_default_run check compile"
  assert_success
}

@test "a command-level log: true seals under the command's own name" {
  # The positive path through run_command's resolver. No fixture sent a
  # `log: true` through it until work on 0065 found the seal call resolving
  # the value a second time.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
commands:
  greet:
    summary: say hello
    run: echo hello
    log: true
YAML
  )"
  run_in_project "$proj" greet
  assert_success
  assert_output_contains "verdict:"
  assert_file_exists "$proj/tmp/greet/LATEST_GREET.errors"
  assert_file_empty "$proj/tmp/greet/LATEST_GREET.errors"
}

@test "an option with no log: runs bare, so an interactive command is not teed" {
  # Opt-in for a reason: `server` and `iex` are long-running and never exit, so
  # teeing them would buffer the output a developer is watching and seal nothing.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
commands:
  server:
    summary: dev server
    options:
      web:
        summary: not a gate
        run: echo serving
YAML
  )"
  run_in_project "$proj" server web
  assert_success
  assert_output "serving"
  refute_output_contains "verdict:"
  assert_directory_not_exists "$proj/tmp"
}

@test "a declared gate seals RED and its grammar applies" {
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
commands:
  build:
    summary: Build targets
    options:
      cli:
        summary: the CLI crate
        run: ./failing-build
        log: true
        grammar: generic
YAML
  )"
  # A script rather than an inline `sh -c "..."`: the declarative `run:` is
  # word-split, never evalled, so quotes in it are literal. A
  # command line that needs real quoting needs a script, which is the boundary
  # working as intended.
  cat >"$proj/failing-build" <<'SH'
#!/usr/bin/env bash
echo "Error: link failed"
exit 2
SH
  chmod +x "$proj/failing-build"
  run_in_project "$proj" build cli
  assert_exit_code 2
  seal="$proj/tmp/build/LATEST_CLI.errors"
  [ -s "$seal" ]
  assert_file_contains "$seal" "Error: link failed"
  refute_file_contains "$seal" "log tail"
}

@test "all points at a declared gate's seal, exactly as it does a built-in's" {
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
commands:
  build:
    summary: Build targets
    options:
      good:
        summary: fine
        run: echo ok
        log: true
      bad:
        summary: breaks
        run: ./breaks
        log: true
YAML
  )"
  printf '#!/usr/bin/env bash\necho "Error: nope"\nexit 1\n' >"$proj/breaks"
  chmod +x "$proj/breaks"
  run_in_project "$proj" build all
  assert_failure
  assert_output_contains "FAILED: bad"
  assert_output_contains "$proj/tmp/build/"
  assert_output_contains ".BAD.errors"
}

@test "a declared option runs at the project root, not the caller's directory" {
  # `mix test` / `cargo build` are project commands. Every corpus runner cd'd to
  # the root first; devbin does it once, for shipped and declared options alike,
  # so `bin/devbin build cli` means the same thing from any directory.
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
commands:
  build:
    summary: Build targets
    options:
      here:
        summary: reports its directory
        run: ./whereami
        log: true
YAML
  )"
  printf '#!/usr/bin/env bash\nprintf "cwd=%%s\\n" "$PWD"\n' >"$proj/whereami"
  chmod +x "$proj/whereami"
  mkdir -p "$proj/deep/nested"
  # NOT devbin_run, which cd's to the project itself before invoking: under it
  # the caller NEVER stands anywhere else, so the second half of this arm's own
  # title could not fail. The caller has to actually be in the nested directory
  # for the claim to have a way of going wrong (found vacuous under 0082).
  run bash -c 'cd "$1/deep/nested" && "$1/bin/devbin" build here </dev/null' _ "$proj"
  assert_success
  assert_output_contains "cwd=$proj"
  refute_output_contains "cwd=$proj/deep/nested"
  # And the seal landed under the project root too, matching the verdict line.
  assert_file_exists "$proj/tmp/build/LATEST_HERE.errors"
}

# ============================================================================
# THE EMPTY CRITIC RUN -- DECLARED, NOT SILENT
# ============================================================================
#
# `check critic` reads STAGED files, so its corpus is a SELECTION and not a
# suite, and run_gate's promotion counts and does nothing else. Giving this gate
# a counting grammar was right -- it had passed vacuously three times running --
# but on its own it made the ORDINARY case red, which is how a gate teaches
# people to ignore it.
#
# The split under test: a DEFAULT corpus that scans nothing is not applicable
# and says so; an EXPLICIT corpus that scans nothing is a failure. The first
# version of this keyed on `git diff --cached` being empty instead, and it FIRED
# ON MARKDOWN -- five staged .md files reddened a gate about source code. That
# is what "staging a doc does not redden a gate about source code" below
# exists to hold down.

# A project whose critic is a stub, so the only thing varying between the tests
# is the corpus, and the census where a test gives one (lua_census). `scan`
# controls whether the stub reports work done; the languages are the rest of the
# arguments, elixir with none. The runner's two lines are the ones Intent's
# critics.md declares ("Headless runner"), so a change of them there is a change
# here and in lib/runlog's counter. They replaced lines that no runner printed
# any more, over which the arms below were green (Id7344cf). Its armed census,
# which lib/critic asks first with --format json, arms one rule, so the gate goes
# on to the run; a language with a census file answers that, at exit CENSUS_RC.
# A project with an answer file prints that in place of the two lines (I11ab868).
# In a project with a census-stderr file, the census call writes a line to the
# stderr it is given, and puts in that file the path of each file under TMPDIR
# that holds the line, while it runs (Iabe2340).
critic_proj() {
  local proj scan="${1:-none}"
  local -a langs=(elixir)
  [ $# -lt 2 ] || langs=("${@:2}")
  proj="$(create_test_project criticdemo)"
  install_devbin "$proj" >/dev/null
  cat >"$proj/bin/.devbin/config.yaml" <<'YAML'
project:
  name: criticdemo
  languages:
    - elixir
YAML
  mkdir -p "$proj/intent/.config"
  jq -cn '{languages: $ARGS.positional}' --args "${langs[@]}" >"$proj/intent/.config/config.json"
  mkdir -p "$proj/fakebin"
  cat >"$proj/fakebin/intent" <<SH
#!/bin/sh
[ "\$1" = critic ] || exit 0
if [ "\$2" = --languages ]; then printf '%s\n' ${langs[*]}; exit 0; fi
census="$proj/census.\$2"
case " \$* " in
  *" --format json "*)
    if [ -f "$proj/census-stderr" ]; then
      printf 'census stderr\n' >&2
      grep -rlF 'census stderr' "\$TMPDIR" >"$proj/census-stderr" || :
    fi
    [ -f "\$census" ] || { printf '{"armed": 1}\n'; exit 0; }
    cat "\$census"
    exit "\${CENSUS_RC:-0}"
    ;;
esac
[ ! -f "$proj/answer" ] || { cat "$proj/answer"; exit 0; }
files=0
for a in "\$@"; do [ "\$a" != --files ] || files=\$((files + 1)); done
[ "\$files" -gt 0 ] || files="\$(git -C "$proj" diff --cached --name-only | grep -c .)"
if [ "$scan" = some ] && [ ! -f "\$census" ]; then
  printf 'ok: no %s findings at severity >= warning across %s file(s)\n' "\$2" "\$files"
else
  printf 'no %s rule was asked of any of the %s file(s) given\n' "\$2" "\$files"
fi
exit 0
SH
  chmod +x "$proj/fakebin/intent"
  git -C "$proj" init -q
  git -C "$proj" config user.email dev@test
  git -C "$proj" config user.name dev
  echo "$proj"
}

# lua_census <proj> [<jq filter>] -- what the stub answers for lua's census: no
# rule armed, each one declared unanswerable and none disabled, which Intent
# answers for a language no headless run can ask, changed by <jq filter> where
# one is given. So each refused census below is the passing one, changed once.
lua_census() {
  jq -cn '["LUA-A", "LUA-B"]
    | {armed: 0, total: length, disabled: [], census: map({rule: ., arming: "declared"})}
    | '"${2:-.}" >"$1/census.lua"
}

# What check critic says where no file of a corpus that its caller gave was counted
# as examined: the count is zero, or there is none.
_CRITIC_UNEXAMINED="no file was counted as examined (if intended: pass --allow-empty)"

@test "check critic on a clean tree is NOT APPLICABLE, and SAYS so" {
  # Green, but never silently: the announcement is the half that was actually
  # complained about, three separate times.
  proj="$(critic_proj)"
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_success
  assert_output_contains "no tests ran"
  refute_output_contains "PROMOTED TO FAILED"
}

@test "staging a doc does not redden a gate about source code" {
  # THE REGRESSION THIS SECTION EXISTS FOR. Keying on "is anything staged" looks
  # right and is wrong: a staged .md is not a critic corpus, and treating it as
  # one puts the gate red for a reason unrelated to source code. Measured on
  # one consumer with five staged .md files before this test existed.
  proj="$(critic_proj)"
  printf '# notes\n' >"$proj/NOTES.md"
  git -C "$proj" add NOTES.md
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_success
  refute_output_contains "PROMOTED TO FAILED"
}

@test "an explicit --files corpus that scans nothing FAILS" {
  # The negative that keeps the original false green closed. The caller named
  # files; examining none of them is never what was intended.
  proj="$(critic_proj)"
  printf 'defmodule X do\nend\n' >"$proj/thing.ex"
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic --files thing.ex
  assert_failure
  assert_output_contains "PROMOTED TO FAILED (check critic): $_CRITIC_UNEXAMINED"
}

@test "a critic that actually scans is judged on its own merits, not waved through" {
  # --allow-empty must not become "this gate cannot fail". With real output the
  # counter is non-zero, so the emptiness escape never engages at all.
  local n
  proj="$(critic_proj some)"
  printf 'defmodule X do\nend\n' >"$proj/thing.ex"
  git -C "$proj" add thing.ex
  n="$(git -C "$proj" diff --cached --name-only | grep -c .)"
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_success
  assert_output_contains "\"examined\":$n"
  refute_output_contains "no tests ran"
}

@test "over an index git cannot read, check critic says git could not say what is staged, never that nothing is (0186)" {
  # A failed `git diff --cached` read as nothing staged: the builtin warned that
  # the critic would examine no files, and Intent's critic then failed on the
  # same git call, under a diagnosis the warning had just contradicted.
  proj="$(critic_proj)"
  # THE CONTROLS: nothing staged says so, and a staged file says nothing of it.
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_success
  assert_output_contains "nothing staged"
  printf 'defmodule X do\nend\n' >"$proj/thing.ex"
  git -C "$proj" add thing.ex
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_success
  refute_output_contains "nothing staged"
  refute_output_contains "git could not say what is staged"
  break_git_index "$proj"
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_failure
  assert_output_contains "git could not say what is staged"
  assert_output_contains "so the critic was not run -- fatal: .git/index: index file smaller than expected"
  refute_output_contains "nothing staged"
}

@test "in a project that is not a git checkout, check critic says so in devbin's words, never git's usage error (0186)" {
  # Outside a repository git takes `diff` for `diff --no-index`, which has no
  # --cached, so the stop carried a usage error as its reason.
  proj="$(critic_proj)"
  # THE CONTROL: in the checkout, nothing staged says so and passes.
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_success
  assert_output_contains "nothing staged"
  rm -rf "$proj/.git"
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_failure
  assert_output_contains "is not a git checkout, so nothing can be staged and the critic was not run"
  refute_output_contains "unknown option"
  refute_output_contains "nothing staged"
}

@test "over a commit's own index, which git cannot read, check critic gives that index's reason (0186)" {
  # A commit hook names the index it commits in GIT_INDEX_FILE, and the probe
  # reads it, as Intent's critic does. The reason was asked through
  # git_readonly, which clears it: it read the repository's own index, which
  # reads, and the stop gave no reason at all.
  proj="$(critic_proj)"
  : >"$DEVBIN_TEST_TMPDIR/cut.index"
  # THE CONTROL: with the repository's own index, nothing staged passes.
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_success
  GIT_INDEX_FILE="$DEVBIN_TEST_TMPDIR/cut.index" PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_failure
  assert_output_contains "so the critic was not run -- fatal: "
  assert_output_contains "index file smaller than expected"
}

@test "a builtin with no gateflags hook is dispatched exactly as before" {
  # The negative control for the MECHANISM: the hook is opt-in per builtin, and
  # every other built-in gate must be untouched by its existence.
  proj="$(critic_proj)"
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check format
  refute_output_contains "no tests ran (--allow-empty)"
}

# ---- which zero the census gives (Id7344cf) ---------------------------------
#
# A rule arms or it does not, whatever the run, so a language each of whose rules
# no headless run can ask arms none from a sound library. Read by its count
# alone, that was an empty library, and check critic failed every project that
# declared such a language, whatever its files held. Only that zero passes.

# run_lua_census <proj> [<jq filter>] -- check critic in <proj>, over
# lua_census's census.
run_lua_census() {
  lua_census "$@"
  PATH="$1/fakebin:$PATH" run devbin_run "$1" check critic
}

# assert_zero_refused <why> -- check critic refused lua's census for <why>, and
# ran no critic over it.
assert_zero_refused() {
  assert_exit_code 1
  assert_output_contains "0 lua rules armed"
  assert_output_contains "$1"
  assert_output_contains "abstained"
  refute_output_contains "nothing is enforced"
  refute_output_contains "rule was asked of any"
}

# assert_zero_unread <what> -- check critic took lua's census for an answer in no
# shape it reads, for <what>, and ran no critic over it.
assert_zero_unread() {
  assert_exit_code 1
  assert_output_contains "$1 in the runner's lua census, so this gate cannot tell why it armed no rule"
  assert_output_contains "refusing rather than guessing"
  refute_output_contains "nothing is enforced"
  refute_output_contains "rule was asked of any"
}

@test "Id7344cf: a language whose library declares each rule unanswerable passes check critic, which says that nothing is enforced for it, with the counts, and runs it" {
  local proj n
  proj="$(critic_proj none lua)"
  run_lua_census "$proj"
  n="$(jq '.census | length' "$proj/census.lua")"
  assert_success
  assert_output_contains "nothing is enforced for lua: a headless run can ask none of its $n rule(s) (0 armed, $n declared unanswerable)"
  assert_output_contains "no lua rule was asked of any of the"
  # It reads as the empty run it is, and its seal says that it examined nothing.
  assert_output_contains "no tests ran (--allow-empty)"
  assert_output_contains '"examined":0'
}

@test "Id7344cf: beside a language that examined files, one that can be asked nothing leaves the run's count to the other" {
  local proj n
  proj="$(critic_proj some elixir lua)"
  printf 'defmodule X do\nend\n' >"$proj/thing.ex"
  git -C "$proj" add thing.ex
  n="$(git -C "$proj" diff --cached --name-only | grep -c .)"
  run_lua_census "$proj"
  assert_success
  assert_output_contains "nothing is enforced for lua"
  assert_output_contains "\"examined\":$n"
  refute_output_contains "no tests ran"
}

@test "Id7344cf: files named to check critic where nothing can be asked of them FAIL, saying that none was counted as examined" {
  local proj
  proj="$(critic_proj none lua)"
  lua_census "$proj"
  printf 'local x = 1\n' >"$proj/a.lua"
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic --files a.lua
  assert_failure
  assert_output_contains "nothing is enforced for lua"
  assert_output_contains "PROMOTED TO FAILED (check critic): $_CRITIC_UNEXAMINED"
  # The caller's own --staged is a corpus given, as the files are.
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic --staged
  assert_failure
  assert_output_contains "PROMOTED TO FAILED (check critic): $_CRITIC_UNEXAMINED"
  # THE CONTROL: the way out that the failure gives is one.
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic --files a.lua --allow-empty
  assert_success
  assert_output_contains "no tests ran (--allow-empty)"
}

@test "I11ab868: files named to check critic in whose output devbin finds no count FAIL, saying so, and with no arguments the run passes as before" {
  # The counter reads the runner's two lines. A line that the runner changes is
  # one it does not read, as Intent 3.2.1's was, so nothing says that a file was
  # examined.
  local proj answer="elixir: every file read, no findings"
  proj="$(critic_proj some)"
  printf 'defmodule X do\nend\n' >"$proj/thing.ex"
  printf '%s\n' "$answer" >"$proj/answer"
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic --files thing.ex
  assert_failure
  assert_output_contains "$answer"
  assert_output_contains "PROMOTED TO FAILED (check critic): $_CRITIC_UNEXAMINED"
  assert_output_contains '"verdict":"red","exit":0,'
  assert_output_contains '"examined":null,'
  # The way out that the failure gives is one.
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic --files thing.ex --allow-empty
  assert_success
  assert_output_contains "nothing was counted (--allow-empty)"
  refute_output_contains "PROMOTED TO FAILED"
  # THE CONTROL: the default corpus, which may hold nothing, needs no count.
  git -C "$proj" add thing.ex
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_success
  assert_output_contains "$answer"
  refute_output_contains "PROMOTED TO FAILED"
  refute_output_contains "nothing was counted"
}

@test "Id7344cf: check critic refuses an empty rule library as one, and never as a library that declares each of its no rules" {
  local proj
  proj="$(critic_proj none lua)"
  # The runner prints its answer at exit 2 for this zero alone.
  CENSUS_RC=2 run_lua_census "$proj" '.total = 0 | .census = []'
  assert_zero_refused "the rule library answered EMPTY"
}

@test "Id7344cf: check critic refuses an undeclared rule in a census that armed none, by name" {
  local proj
  proj="$(critic_proj none lua)"
  run_lua_census "$proj" '.census[1].arming = "undeclared"'
  assert_zero_refused "the library does not declare each of its rules unanswerable: LUA-B (undeclared)"
}

@test "Id7344cf: check critic refuses an unrunnable rule in a census that armed none, by name" {
  local proj
  proj="$(critic_proj none lua)"
  run_lua_census "$proj" '.census[1].arming = "unrunnable"'
  assert_zero_refused "the library does not declare each of its rules unanswerable: LUA-B (unrunnable)"
}

@test "Id7344cf: check critic refuses an arming word it does not know, by name" {
  local proj
  proj="$(critic_proj none lua)"
  run_lua_census "$proj" '.census[1].arming = "sometimes"'
  assert_zero_refused "the library does not declare each of its rules unanswerable: LUA-B (sometimes)"
}

@test "Id7344cf: check critic refuses a census that armed none because the project disabled rules, naming them, with rules left or none" {
  local proj
  proj="$(critic_proj none lua)"
  run_lua_census "$proj" '.disabled = [.census[1].rule] | .census |= .[:1] | .total = (.census | length)'
  assert_zero_refused "the project's .intent_critic.yml disables LUA-B"
  # With none left the total is 0, which is no empty library.
  run_lua_census "$proj" '.disabled = [.census[].rule] | .census = [] | .total = 0'
  assert_zero_refused "the project's .intent_critic.yml disables LUA-A, LUA-B"
  refute_output_contains "EMPTY"
}

@test "Id7344cf: check critic refuses an answer that armed none and has no census, as one it cannot read" {
  local proj
  proj="$(critic_proj none lua)"
  run_lua_census "$proj" 'del(.census)'
  assert_zero_unread "0 \`armed\`, and no \`census\`"
}

@test "Id7344cf: check critic refuses a census with fewer rows than its total, as one it cannot read" {
  local proj rows total
  proj="$(critic_proj none lua)"
  run_lua_census "$proj" '.census |= .[:1]'
  rows="$(jq '.census | length' "$proj/census.lua")"
  total="$(jq .total "$proj/census.lua")"
  assert_zero_unread "0 \`armed\`, and $rows \`census\` row(s) to a \`total\` of $total"
}

@test "Id7344cf: check critic refuses an answer that armed none with no total, no disabled list, or a row that is none, as one it cannot read" {
  local proj
  proj="$(critic_proj none lua)"
  run_lua_census "$proj" 'del(.total)'
  assert_zero_unread "0 \`armed\`, and no \`total\`"
  run_lua_census "$proj" 'del(.disabled)'
  assert_zero_unread "0 \`armed\`, and no \`disabled\`"
  run_lua_census "$proj" '.census |= map(.rule)'
  assert_zero_unread "0 \`armed\`, and no row that reads"
}

@test "Iabe2340: the census call of check critic puts the runner's stderr in a file under TMPDIR, and removes the file" {
  # macOS's mktemp, given no template, put that file in the per-user temp
  # folder whatever TMPDIR said, so a test's TMPDIR never held it. The stub
  # names each file under TMPDIR that holds what it wrote to its stderr.
  local proj where f
  proj="$(critic_proj)"
  : >"$proj/census-stderr"
  PATH="$proj/fakebin:$PATH" run devbin_run "$proj" check critic
  assert_success
  where="$(cat "$proj/census-stderr")"
  [ -n "$where" ] || fail "while the census call ran, no file under TMPDIR ($TMPDIR) held the runner's stderr"
  while IFS= read -r f; do
    [ ! -e "$f" ] || fail "the census call's stderr file was left at $f"
  done <<<"$where"
}

@test "I70f93a5: test shell handed a path runs that path alone, as devbin's own test bats does, and adds tests/ only when no argument is a path" {
  # It ran `bats tests <args>`, so a targeted run took in the whole of tests/.
  # Both now take their command from bats_suite_cmd (lib/batsuite).
  local proj
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - shell
YAML
  )"
  mkdir -p "$proj/tests"
  printf '%s\n' '@test "a fine" { true; }' >"$proj/tests/a.bats"
  printf '%s\n' '@test "b broken" { false; }' >"$proj/tests/b.bats"
  run_in_project "$proj" test shell tests/a.bats
  assert_success
  assert_output_contains "ok 1 a fine"
  refute_output_contains "b broken"
  # The control: a filter is no path, so tests/ is added and both files run.
  run_in_project "$proj" test shell --filter broken
  assert_failure
  assert_output_contains "not ok 1 b broken"
}
