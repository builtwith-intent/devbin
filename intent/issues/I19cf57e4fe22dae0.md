---
issue: I19cf57e
title: A cut's seal and confirm can name a base other than the commit it releases on, when a commit is in flight as the cut opens
status: CLOSED
severity: medium
created: 2026-12-11
closed: 2026-12-11
reporter: Matthew Sinclair
---

## What is broken

`release cut` reads its base more than once and compares none of the reads. When a commit is in its pre-commit gate as the cut opens:

- the RELEASE seal's `commit` field names the old HEAD with `+dirty`, which names no commit;
- the confirm names the old HEAD as the base;
- the commit step commits on the new HEAD.

Intent's v3.7.1 cut found this on 2026-12-10 (Intent issue I5ce9254, its run 6b42f1cc). intent-vc routed it to devbin on 2026-12-11, because the fix is in devbin's files. In that cut it did no harm: the commit in flight added only 4 event files, which `release.unread` lists. If it had carried code, the release would carry code that the core pre-flight did not read and the confirm did not name.

## Cause

The lines are devbin's. Intent's vendored copies of these three files are the same.

1. The `cut)` arm runs `run_gate ... -- cut_run` (`lib/cmd/release:6291`). `note_invocation` reads `git_head_identity` once, as the gate opens (`lib/runlog:470`). The seal's `commit` field is that read.
2. `git_head_identity` leaves the `release.unread` paths out only in a process that loaded the list (issue 0355). `cut_run` loads it inside the gate (`lib/cmd/release:2940`), in the gate's subshell, so neither the open read nor the close read leaves those paths out. `release gates` loads it before its gate opens (`lib/cmd/release:951`), so its seal leaves them out.
3. The resolve step reads HEAD once, into `commit` (`lib/cmd/release:2982`). The confirm heading names `commit` (line 3636). The commit step commits on HEAD as it is at that time (line 3761). Nothing compares the two.
4. `release_preflight_run` refuses a HEAD move only while one of its commands runs (`lib/release.steps:895`).

## The fix

This is the recommendation in Intent's I5ce9254.

1. A cut has one base: the commit that the gate's open read names. The pre-flight judges it, the confirm names it, and the commit step commits on it.
2. The resolve step refuses when HEAD is not the base, or when the open read is not clean outside `release.unread`.
3. The cut reads HEAD again at the end of pre-flight, after the confirm and before the stamp step, and before `git commit`. If HEAD is not the base, the cut refuses. The refusal names both commits and says that a commit landed in this checkout while the cut ran. The remedy: let the commit land, then run the cut again.
4. The `cut)` arm loads `release.unread` before `run_gate` opens the RELEASE gate, as `release gates` does.

An option: the cut also refuses at its open while `.git/index.lock` exists.

## Proof

Each new refusal gets an arm that goes red on the current code first. Two cases: a commit that lands between the resolve and the commit step, and a seal opened with only `release.unread` paths dirty, which must name one clean commit.

## Reach

Each project that vendors devbin's kit gets the fix through the fleet sweep after the release that carries it. Intent gets it that way.

## Ruling on fix 2 (vc, 2026-12-11 06:28Z by date -u)

The resolve refuses when HEAD is not the base. It does not also refuse when the open read is dirty outside `release.unread`. The tree rule stays as `docs/configuration.md` writes it: while the tag is absent, the working tree may be dirty only inside what the release owns. That rule lets a person commit `devbin_version` first and write the note by hand (`docs/releasing.md`, step 3), and it lets the next run commit a stamp that a killed run left. Two releasecut arms prove those cases. A commit in flight at the open is still caught: either it lands, and a HEAD check refuses, or its paths stay dirty outside what the release owns, and the tree rule refuses. hv's approved scope (vc decision 511) named the HEAD checks only.

The index.lock refusal is taken. It reads the lock's path with `git rev-parse --git-path index.lock`, so that it works in a linked worktree. Its message also names a `git status` that refreshes the index as a cause, and its first remedy is to run the cut again in a moment.

Resolution: Fixed by 56dc9e04bdf6. A cut has one base, the commit that the RELEASE gate's open read names, and the seal names it clean when the tree is dirty only under release.unread. While the tag is absent, the cut reads HEAD again at the resolve, at the end of pre-flight, after the confirm step and before git commit. It stops, naming both commits, when HEAD is not the base. The resolve also stops while git's index is locked. The tree rule does not change (vc decision 512). Proof: dc's Desk run, rc=0 at 2026-12-11 07:35:28Z by date -u. The 6 new releasecut arms failed at the base and passed at the tip. releasecut and releasepublish ran whole, with 52 more readers by exact title, 169 treescan arms, scan-added and lint.

---

_Generated by Intent v3 from the issue canon. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
