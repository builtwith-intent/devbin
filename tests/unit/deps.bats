#!/usr/bin/env bats
# deps.bats -- the built-in `deps`: each option fetches what the project's lock
# file names, through the language's own tool, which fails where the lock
# would change, and each is a sealed gate (ST7c3a851/0c9eb20d).

load "../lib/test_helper"

setup() { devbin_setup; }
teardown() { devbin_teardown; }

# fake_tool <name> -- a <name> first on PATH that prints the words it was
# given and exits 0, so an arm reads the exact line the option runs.
fake_tool() {
  local dir="$BATS_TEST_TMPDIR/fakebin"
  mkdir -p "$dir"
  printf '#!/bin/sh\nprintf "ran:%s args=%%s\\n" "$*"\n' "$1" >"$dir/$1"
  chmod +x "$dir/$1"
  printf '%s' "$dir"
}

@test "0c9eb20d: deps elixir runs mix deps.get --check-locked, as a sealed gate" {
  local proj bin
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - elixir
YAML
  )"
  bin="$(fake_tool mix)"
  PATH="$bin:$PATH" run devbin_run "$proj" deps elixir
  assert_success
  assert_output_contains "ran:mix args=deps.get --check-locked"
  [ -f "$proj/tmp/deps/LATEST_DEPSEX.errors" ] || fail "deps elixir left no seal at tmp/deps/LATEST_DEPSEX.errors"
}

@test "0c9eb20d: deps rust runs cargo fetch --locked, as a sealed gate" {
  local proj bin
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - rust
YAML
  )"
  : >"$proj/Cargo.toml"
  bin="$(fake_tool cargo)"
  PATH="$bin:$PATH" run devbin_run "$proj" deps rust
  assert_success
  assert_output_contains "ran:cargo args=fetch --locked"
  [ -f "$proj/tmp/deps/LATEST_DEPSRS.errors" ] || fail "deps rust left no seal at tmp/deps/LATEST_DEPSRS.errors"
}
