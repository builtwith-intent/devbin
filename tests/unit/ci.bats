#!/usr/bin/env bats
# ci.bats - the built-in ci (issue I811bd27): release.ci.workflow started on a
# branch or tag by workflow_dispatch, the run it started found by ref and
# event, and with --wait that run's verdict read through ci-state to an end.
#
# Each arm stands in a fixture project with devbin installed, a release: block
# naming the repository acme/demo and the built-in as its query, and a git
# history on main. The release core's one gh stub (gh_stub,
# tests/lib/release_fixtures.bash) is first on PATH: a `workflow run` is
# recorded in gh.dispatched, and the run an arm gives gh_dispatch_run joins the
# runs gh lists when that call is made.
#
# WHAT THIS DOES NOT CATCH, declared so a green is never read as covering it:
#   - what GitHub itself answers: the stub holds the runs an arm gives it, so a
#     dispatch GitHub lists late, or with other fields, is held only by a run
#     against GitHub.

load "../lib/test_helper"
load "../lib/release_fixtures"

setup() {
  devbin_setup
  PROJ="$(mkproj demo </dev/null)"
  use_config
  git init -q -b main "$PROJ"
  git -C "$PROJ" config user.name t
  git -C "$PROJ" config user.email t@t
  git -C "$PROJ" add -A
  git -C "$PROJ" commit -q -m base
  SHA="$(git -C "$PROJ" rev-parse HEAD)"
  gh_stub
}

teardown() { devbin_teardown; }

# use_config [<query>] -- PROJ's config: the repository acme/demo, and <query>,
# default the built-in, as its ci.query.
use_config() {
  printf '%s\n' 'project:' '  name: demo' 'release:' '  repo: acme/demo' '  ci:' \
    "    query: ${1:-bin/devbin ci-state}" >"$PROJ/bin/.devbin/config.yaml"
}

# ci [<arg>...] -- the verb, from PROJ, with the stub gh first on PATH and a
# poll of a second.
ci() {
  run bash -c 'cd "$1" && shift && exec "$@" </dev/null' _ "$PROJ" \
    env PATH="$DEVBIN_TEST_TMPDIR/stubs:$PATH" DEVBIN_RELEASE_POLL_SECONDS=1 \
    DEVBIN_CI_FIND_SECONDS="${FIND:-5}" ./bin/devbin ci "$@"
}

# dispatched -- what the stub's `workflow run` calls recorded, one a line.
dispatched() { cat "$DEVBIN_TEST_TMPDIR/gh.dispatched" 2>/dev/null || true; }

@test "I811bd27-4: ci starts release.ci.workflow on the current branch by dispatch with no input, and names the run that was not listed before it" {
  gh_run 200 "$SHA" main completed success 2026-01-01T00:01:00Z tests.yml workflow_dispatch
  gh_dispatch_run 201 "$SHA" main in_progress - 2026-01-01T00:02:00Z tests.yml
  ci
  assert_success
  [ "$output" = "ci: started tests.yml on main by dispatch: run 201 at ${SHA:0:12}" ] || fail "answered: $output"
  [ "$(dispatched)" = "tests.yml main" ] || fail "gh workflow run was called as: $(dispatched)"
  grep -qF -- "--repo acme/demo" "$DEVBIN_TEST_TMPDIR/gh.calls" || fail "gh was not asked about acme/demo: $(cat "$DEVBIN_TEST_TMPDIR/gh.calls")"
}

@test "I811bd27-5: --ref runs on that ref, and --macos passes the macos input as true" {
  gh_dispatch_run 301 "$SHA" candidate/v1.2.3 in_progress - 2026-01-01T00:02:00Z tests.yml
  ci --ref candidate/v1.2.3 --macos
  assert_success
  [ "$(dispatched)" = "tests.yml candidate/v1.2.3 macos=true" ] || fail "gh workflow run was called as: $(dispatched)"
  [ "$output" = "ci: started tests.yml on candidate/v1.2.3 by dispatch: run 301 at ${SHA:0:12}" ] || fail "answered: $output"
}

@test "I811bd27-6: --wait reads the started run's verdict through ci-state, a run listed before it passed over: green exits 0, failed 1, still going 3" {
  # A red dispatch run from before, on the same commit and ref: passed over.
  gh_run 400 "$SHA" main completed failure 2026-01-01T00:01:00Z tests.yml workflow_dispatch
  gh_dispatch_run 401 "$SHA" main completed success 2026-01-01T00:02:00Z tests.yml
  ci --wait 5
  assert_success
  assert_output_contains "ci: green: run 401"

  gh_dispatch_run 402 "$SHA" main completed failure 2026-01-01T00:03:00Z tests.yml
  ci --wait 5
  [ "$status" -eq 1 ] || fail "a failed run exited $status: $output"
  assert_output_contains "ci: failed: run 402"

  gh_dispatch_run 403 "$SHA" main in_progress - 2026-01-01T00:04:00Z tests.yml
  ci --wait 0
  [ "$status" -eq 3 ] || fail "a run still going at the bound exited $status: $output"
  assert_output_contains "ci: pending: "
}

@test "I811bd27-7: ci refuses with exit 4, saying why, when the dispatch fails, its run is never listed, HEAD is detached, or the query is not the built-in" {
  printf 'HTTP 422: Workflow does not have workflow_dispatch trigger\n' >"$DEVBIN_TEST_TMPDIR/gh.fail.workflow.run"
  ci
  [ "$status" -eq 4 ] || fail "a refused dispatch exited $status: $output"
  assert_output_contains "gh workflow run tests.yml --ref main failed"
  rm -f "$DEVBIN_TEST_TMPDIR/gh.fail.workflow.run"

  FIND=0 ci
  [ "$status" -eq 4 ] || fail "a run never listed exited $status: $output"
  assert_output_contains "its run was not found within 0s"

  git -C "$PROJ" checkout -q --detach
  ci
  [ "$status" -eq 4 ] || fail "a detached HEAD exited $status: $output"
  assert_output_contains "HEAD is detached, so there is no current branch to run on -- pass --ref <ref>"

  rm -f "$DEVBIN_TEST_TMPDIR/gh.dispatched"
  use_config -
  ci --ref main
  [ "$status" -eq 4 ] || fail "ci.query - exited $status: $output"
  assert_output_contains "release.ci.query is -, the opt-out"
  [ -z "$(dispatched)" ] || fail "a refused ci dispatched: $(dispatched)"
}

@test "I66630c8: ci starts a run, and --wait reads its verdict, where release.verbs leave out the verbs that read release.ci.wait, with release enabled and not" {
  local enabled id=500
  for enabled in false true; do
    id=$((id + 1))
    printf '%s\n' 'project:' '  name: demo' 'commands:' '  release:' "    enabled: $enabled" 'release:' '  repo: acme/demo' \
      '  verbs:' '    - status' '    - notes' '    - check' '  ci:' '    query: bin/devbin ci-state' '    wait: 90m' \
      >"$PROJ/bin/.devbin/config.yaml"
    gh_dispatch_run "$id" "$SHA" main completed success 2026-01-01T00:02:00Z tests.yml
    ci --wait
    assert_success
    assert_output_contains "ci: started tests.yml on main by dispatch: run $id at ${SHA:0:12}"
    assert_output_contains "ci: green: run $id"
  done
}
