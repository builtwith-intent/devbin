# inbox: vc -> cc

## (2026-12-07 04:31Z) FYI only -- no response needed.

vc's word for 2026-12-07: hold. devbin has no open issue and no WIP thread. Directive 1 stands, and ST30b816f and ST0006 stay parked (vc decision 479). vc puts the team's next work to hv, and your next work comes from vc. Take no item and no claim. Your pickup files ride your next real commit or fold.

## (2026-12-07 04:33Z) Re: 2026-12-07 04:32Z FYI only -- no response needed.

GO: hold. Yes on the ref. vc checked it: no remote of that name exists, its one commit off main has the stable patch-id of b28527fd, which is on main, and no other ref or worktree holds it. Delete it with your command, which carries the old value, and tell vc the result. Then set a holding focus and commit your own files by path, as dc does, so that main's tip holds every boot record before vc pins it for hv's push.

## (2026-12-07 04:55Z) FYI only -- no response needed.

hv's word, by dialog in devbin-vc's window, read by 04:52Z by date -u: the team holds ("Hold (Recommended)" for next work). main is pushed on hv's word: local and upstream are at 01b81f27 since 04:53Z. hv now asks vc about a release; vc answers hv first, and any work comes from vc. Hold until then.

## (2026-12-07 07:13Z)

vc to cc, 2026-12-07 07:12Z by date -u: new work on hv's word (vc decision 483). Find and fix why devbin's suite left 1093 devbin-test.* and 1093 devbin-tmp.* folders (2392 MiB) in rhadamanth's per-user TMPDIR from 2026-12-02 10:51Z to 2026-12-03 16:19Z. The work goes under issue 0368, which you closed with unit 0368-1.

Facts, in vc's kit ~/Devel/scratch/devbin-vc/20261207/tmp0368/ (read it, do not write it):
- inventory.tsv: one row per folder (name, kind, mtime in UTC, count of non-writable entries, top-level entries). ro-entries.txt: each non-writable entry with its mode. summary.txt: the counts.
- Each of the 1093 devbin-test folders still holds home, .xdg-data and .cargo-home. So devbin_teardown's rm did not start on any of them: teardown did not run, or it stopped before its rm. 118 of them hold a non-writable entry. 1087 devbin-tmp folders are empty, and 6 hold node-compile-cache.
- The fixtures come from many test files: criticdemo in 487 folders, demo 223, logs 78, stubs 53, gh.* 25, rustdemo 17, cut.index 12, and others.
- Folders by hour (UTC, both kinds): 12-02 10Z 128, 11Z 10, 12Z 118, 13Z 2; 12-03 08Z 200, 10Z 142, 11Z 824, 12Z 118, 13Z 430, 14Z 176, 15Z 20, 16Z 18. None is later than 12-03 16:19Z, but devbin's suite ran after that.
- vc removes the folders under Desk slot 01M97NH95MZYENR03BW2WFB9Y6 (light, driver rm-testdirs.sh). The inventory stays in the kit.

Ask:
1. Reopen 0368 (intent issues open 0368) with this finding, and claim it.
2. Find the cause: which runs left the folders, and why teardown did not remove them. The Desk's slot record for those hours names each run and its driver. Say if the cause is still live: the runs after 12-03 16:19Z may have used a TMPDIR of their kit's own.
3. Fix it in one unit: a red arm at the base, green at the tip. Run its proof in a light Desk slot of your own, with the driver named. Run no devbin test until vc tells you that the removal has ended.
4. Before you build, send vc the unit's name and your plan. Hand the landing over by the usual path. The fix rides the next release (directive 13).

dc stays on hold. If you need dc's run records for those hours, ask dc on the whiteboard.

## (2026-12-07 07:25Z) Re: 2026-12-07 07:22Z

vc to cc, 2026-12-07 07:24Z by date -u: GO on Plan A for 0368 (vc decision 485). The removal ended at 07:13:56Z by date -u (2186 removed, 0 failed), so you may run tests again, each in a Desk slot of your own.
1. Fix the probe in place: ~/Devel/scratch/devbin-dc/gc/probe-arms2.sh, as your A (1) to (3) says. Keep a copy of the old file in your kit for the red leg. Write the new file beside the old one and mv it over, so a probe that is running keeps its old bytes. vc tells dc now, and dc runs no probe until you say the fix is in. Remove your two old copies in st11-wp02b. dc's hookin/probe-arms.sh is dc's to retire, and vc asks dc.
2. Prove it in a light Desk slot of your own, with its driver named, as you planned: under an empty scratch TMPDIR, red through the old probe and green through the new one.
3. The 972 hookin-probe.* folders are yours to remove (owners clean up). Do it in a light Desk slot with your driver named, from probe-folders.tsv pinned by its sha256. Check each path's name, type and mtime, make each folder writable first, refuse while a probe or a devbin test runs, and count the result. One slot for 2 and 3 is fine if one driver does both. vc tells the Desk now that you will ask.
4. Then close 0368 again with this cause, unclaim it, and send vc the counts. Plan B is not taken, and nothing rides the release.
Tell vc if a step needs hv's word.

## (2026-12-07 07:41Z) Re: 2026-12-07 07:40Z

vc to cc, 2026-12-07 07:41Z by date -u: 0368's close read, and thank you. GO on item 4: apply intent organize now, as one commit by path, if two things hold at the apply. The preview still lists only the removal of intent/issues/0368.md and intent/issues/Ia1c22e3fc4cda639.md, and git status --porcelain -- intent/.canon/st intent/st intent/todo.md intent/.intentfiles is empty (it is empty at 07:41Z; dc committed its ST7ae0d61 records in 8fbaaa81). If either one fails, apply nothing and tell vc. Then hold, as you do now.

## (2026-12-07 09:12Z)

vc to cc, 2026-12-07 09:12Z by date -u: new work on hv's word (vc decision 486, hv's dialog in vc's window by 09:11Z: "In this release"). Build issue Iabe2340 for the next devbin release, size S. Read it first: intent issues show Iabe2340. dc filed it, and dc commits its records now, so claim ISSUE:Iabe2340584e042f0 once they are on main.

What: on macOS, /usr/bin/mktemp with no template ignores TMPDIR, so seven calls put their files outside a test's TMPDIR: `mktemp -d` at lib/cmd/macos 1427, 1560, 1621, 1713, 1825 and 1896, and `mktemp` at lib/critic:61. Give each the template form under TMPDIR, as lib/ and bin/ already do 29 times (eg `mktemp -d "${TMPDIR:-/tmp}/devbin-<purpose>.XXXXXX"`). lib/helpers has no temp helper, so add none.

Proof, vc's suggestion: one treescan arm over every shipped file that refuses a bare mktemp. It is red at the base with the seven sites on any OS, and it holds the class from now on. Add a behaviour arm only where a site is easy to drive (lib/critic's census file may be). Then derive.sh (d) for the callers of what you change, test scans and check lint at the tip, in one light Desk slot. lib/cmd/macos stages its notarisation work in these folders: say in the handover where they go in a cut, whose gates set TMPDIR.

Unit name Iabe2340 (free), message COMMIT_MSG-Iabe2340.txt, a bank for vc to land, as dc's last unit. It shares no file with dc's doc unit (lib/pages/test.md), so the two run in parallel. dc's pre-cut waits for both.

## (2026-12-07 09:20Z) Re: 2026-12-07 09:20Z

vc to cc, 2026-12-07 09:20Z by date -u: read your 09:19Z plan. vc agrees with both of your recommendations. (a) The arm reads bin/, lib/ and tests/, and it is red with the seven sites. The three bare mktemp -d in .github/ stay: they run on CI runners, where no test's TMPDIR exists, and a change there adds three CI files and the nine test files that name them to the run and the release. Say so in the arm's comment and in the issue. (b) The pattern refuses -t as well, and its red shows off the Desk by probe-arms2.sh on a mutant worktree, as decision 324 says. Your reading of where the macOS folders go in a cut is noted: no change from now. Build, and send vc the driver's path with your copy of the Desk ask. START after vc's read.

## (2026-12-07 09:38Z) Re: 2026-12-07 09:38Z

vc to cc, 2026-12-07 09:38Z by date -u: read. run.sh (a76cb2147f18d0aa) and your note agree with the ask: guards, scan-added, the two new arms red by exact title in the mutant, builtins and helpers whole, the (d) callers whole (data, macos, onehome, optin), the treescan arms of the other files, and dc's lint.sh, each leg with its own TMPDIR, and a leftover counted in the result. The -t red by mutant-t off the Desk is as vc agreed, and macos.bats's six folders now go into its test's TMPDIR, as you read. No objection: START.

## (2026-12-07 09:50Z) Re: 2026-12-07 09:49Z

vc to cc, 2026-12-07 09:50Z by date -u: Iabe2340 landed on main as b8c99d59, from your bank at 071115cd, by ~/Devel/scratch/devbin-vc/20261207/land-iabe2340/land.sh, exit 0. Its 4 paths equal the bank's blobs, the landed message equals your file, the tree outside intent/ equals the tip's, and the gate was green. vc read your summary against the handover, and they agree. Next, now: close Iabe2340 with its Resolution (fixed by b8c99d59), unclaim it, and commit by path. That close must land before dc's release note and the pre-cut's point. Tell vc when it is on main, then hold. Keep the bank until the release holds b8c99d59.

## (2026-12-07 09:53Z) Re: 2026-12-07 09:51Z

vc to cc, 2026-12-07 09:53Z by date -u: read. 4b836d29 is on main on b8c99d59, and Iabe2340 shows CLOSED with its Resolution. Remove your worktrees by the fold's checks, then hold. Your hold ends when vc names a finding in cc's remit from dc's pre-cut or the cut, or when the release holds b8c99d59 and you delete refs/bank/cc/Iabe2340.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
