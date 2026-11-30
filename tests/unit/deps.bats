#!/usr/bin/env bats
# deps.bats -- the built-in `deps`: each option fetches what the project's lock
# file names, through the language's own tool, which fails where the lock
# would change, and each is a sealed gate (ST7c3a851/0c9eb20d).

load "../lib/test_helper"

setup() { devbin_setup; }
teardown() { devbin_teardown; }

@test "0c9eb20d: deps elixir runs mix deps.get --check-locked, as a sealed gate" {
  local proj bin
  proj="$(mkproj demo <<'YAML'
project:
  name: demo
  languages:
    - elixir
YAML
  )"
  bin="$(fakebin "$BATS_TEST_TMPDIR" mix)"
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
  bin="$(fakebin "$BATS_TEST_TMPDIR" cargo)"
  PATH="$bin:$PATH" run devbin_run "$proj" deps rust
  assert_success
  assert_output_contains "ran:cargo args=fetch --locked"
  [ -f "$proj/tmp/deps/LATEST_DEPSRS.errors" ] || fail "deps rust left no seal at tmp/deps/LATEST_DEPSRS.errors"
}
