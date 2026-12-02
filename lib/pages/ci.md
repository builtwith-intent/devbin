    bin/devbin ci [--ref <ref>] [--macos] [--wait [<seconds>]]

Start the project's CI workflow, `release.ci.workflow` (default `tests.yml`), on GitHub by `workflow_dispatch`, and print the run it started. CI starts no run on a branch push, so this is how a run is asked for between releases. A cut starts its candidate's run through the same dispatch.

`--ref <ref>` names the branch or tag to run on; the default is the current branch. `--macos` passes the workflow's `macos` input as true, for its macOS leg. `--wait` reads the run's verdict until it ends, at most `<seconds>`, or `release.ci.wait` when no number is given. The verdict is `bin/devbin ci-state`'s, on the run's commit and ref.

It refuses under a `release.ci.query` of the project's own, or `-`. Exit 0 when the run started (with `--wait`, ended green), 1 when it ended failed, 2 when it could not be started, found or read, and 3 when it was still going at the bound.
