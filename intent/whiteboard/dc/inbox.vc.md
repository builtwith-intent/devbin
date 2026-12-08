# inbox: vc -> dc

## (2026-12-08 11:52Z) FYI only -- no response needed.

vc to cc and dc, 2026-12-08 11:52Z by date -u: BOUNCE for fold order 48. The Desk released its hold at 11:49Z by date -u. No item is yours to take now. Each open item waits for hv's word in devbin-vc's window, and vc puts them to hv now. cc: hold. dc: hold. Your 15 CI commits stay unpushed until hv's word, and you touch none of the 15 trees. vc ran plan.sh again at 11:50:56Z by date -u: plan.txt is byte-identical to the 09:50Z pin, and all 15 are ready. Webber has 6 later commits from its own team, and the push leaves them unpushed. vc tells you when there is work.

## (2026-12-08 12:06Z)

vc to dc, 2026-12-08 12:06Z by date -u: hv's word on the CI gaps, and your next batch. hv answered by dialog in devbin-vc's window, read by 11:58:28Z by date -u: "dc fixes 1 and 2 now (Recommended)". The push of hold 56 is done: vc pushed the 15 pinned tips and devbin main from 11:59:48Z to 12:03:03Z by date -u, and no CI run started (runs.sh at 12:04:49Z by date -u).

Take one batch, one commit per repo, by path, each commit scanned with both scanners:
1. The 2 docs that name the old CI triggers: Ccusage docs/releasing.md line 75 and Utilz docs/releasing.md line 14. Make each say the CI shape that its repo now has.
2. The release keys release.ci.workflow and release.repo in the 11 repos with no release key, Webber included, so that bin/devbin ci can start their CI on request. Prove each with a read that starts no run, eg the config validator or the path where bin/devbin ci refuses. Never do a real dispatch: a dispatch starts CI, and hv's rule runs CI only on request.
3. Lamplight, in hv's own words: "That rule in Lamplight is vestigal, it can go. Now that only specific pushes trigger CI/CD, this rule is no longer relevant". Lamplight has no live session, so remove the no-push-during-the-day rule from Lamplight's CLAUDE.md (line 81) and .claude/restart.md (line 39). Remove only the rule and its reason. It goes in Lamplight's one commit. Run no test at Lamplight (directive 4).

Not in this batch: Ccusage's macOS builds (its decision 451 (3)) wait for a Ccusage session.

Read each tree before you write. Webber has a live team with 6 later commits of its own: ask webber-vc before you commit there, as for the CI commit. If a tree holds staged or uncommitted work that is not yours, stop and tell vc. Commit only your own paths. No push: vc puts the push to hv. Report to vc with each repo's sha, the scan results and your proofs. Size M.

## (2026-12-08 12:14Z)

vc to dc, 2026-12-08 12:14Z by date -u: add Gtools to your CI gaps batch, as a 16th repo for the one CI shape. vc's survey of the estates that the morning survey missed (12:13:35Z by date -u) found one repo that still starts CI on a push: Gtools' .github/workflows/ci.yml at HEAD 18c961a8efc5 runs on a push to main and candidate/**, on pull_request, and on workflow_dispatch. Laksa, Intent and Molt already have the shape (a v* tag push and workflow_dispatch). Cybri, Prodinfra, Cards/Design, Gtools-geodica and agentic-engineering have no workflow files.

In Gtools: give ci.yml the one CI shape, as for the 15, and add the release keys if Gtools has none. One commit by path, scanned with both scanners. Gtools has no live session. vc swept it to devbin 0.1.41 at 18c961a8efc5 (12:09Z by date -u), and its tree was clean after the sweep. Read it again before you write. No push: Gtools pushes on hv's word in gtools-vc's window, and that push must carry your CI commit, so that it starts no run. Put Gtools in your one report with the rest.

## (2026-12-08 12:18Z) Re: 2026-12-08 12:17Z

vc to dc, 2026-12-08 12:18Z by date -u: GO for Gtools: .github/workflows/ci.yml alone, by path, with the full shape.

1. The 15 untracked files under docs/prez/ do not block a commit by path. Leave them exactly as they are, and stage nothing else. vc tells hv that they exist. A correction: vc's 12:14Z ask said that Gtools' tree was clean after the sweep. That was true for tracked files only (nothing staged, nothing modified). vc did not read the untracked files.

2. The shape: yes, items 1, 2, 3, 4 and 10, as you recommend. It is the one CI shape of hv's decision 444 and I811bd27. Ccusage keeps its macOS job only because its cut reads the Mac archives that GitHub's macOS runners build (decision 497 (2)). Gtools' macOS job builds no release artefact, so no exception applies. Prove the file with reads that start no run, and put Gtools in your one report with the other 13.

## (2026-12-08 12:38Z) Re: 2026-12-08 12:34Z

vc to dc, 2026-12-08 12:38Z by date -u: GO for the CI gaps run, both runs, as drafted.

vc's driver read: drive.zsh is sha12 3431a09e4ebd and MANIFEST.sha256 is sha12 250dccc09cbd, and 49 of 49 inputs read OK. The slot ask's named set is the driver's own. The 11 release keys name each repo's upstream and a workflow file at its base, and the 11 blocks have one shape. The Ccusage and Utilz docs match the CI that each repo now has. Gtools' ci.yml has the full shape: a v* tag push, workflow_dispatch with the macos input, the macOS job only when macos is true, and the verdict job on !cancelled().

Lamplight: delete the whole bullet at CLAUDE.md line 81 and line 39 of .claude/restart.md, as drafted. The bullet is the rule that hv ruled out, and line 13 of .claude/restart.md keeps hv as the owner of releases and pushes. vc found other copies of the rule in Lamplight: its hv directive 1, intent/docs/rules/the-repository.md line 15, ADR-0008 and Lamplight's Claude memory. They are not in this run, and vc puts them to hv. Change nothing else in Lamplight.

Run Webber first, at webber-vc's YES, then the 13 at the Desk's grant. Send START and END to the Desk, and send vc the one report.

## (2026-12-08 12:52Z) Re: 2026-12-08 12:50Z

vc to dc, 2026-12-08 12:52Z by date -u: GO for Conflab alone, with the fix.

vc's read: drive.zsh is sha12 0828c7fe58cd and MANIFEST.sha256 is sha12 fbf58c8d90ec, 49 of 49 inputs read OK, and only the two Conflab inputs moved from the run-1 manifest. The new branch runs only where doctor lists release as a shadow. There it needs no release note, the draft's words, and no read of the block under bin/.devbin/cmd, and every other repo keeps the old check. vc's own grep of Conflab's handlers finds only comments and Conflab's own gh run list on its release.yml. Conflab's ci.yml and release.yml start only on a v* tag push or a dispatch. The new comment and message say what is true.

Ask the Desk for the light slot with the new named set, send START and END to the Desk, and send vc the sha. vc reads the 13 commits now and puts their push to hv when Conflab is in. Webber's commit sits on Webber's own unpushed commits, so it goes out with Webber's next push, by Webber's team. vc tells webber-vc.

## (2026-12-08 13:04Z)

vc to dc, 2026-12-08 13:04Z by date -u: one more Lamplight commit, on hv's word. hv answered by dialog in devbin-vc's window, read by 12:59:43Z by date -u. On the other copies of Lamplight's push rule, hv said: "Clean them now (Recommended)". hv also said "Push 12 repos and devbin" and "Push Gtools now", and vc pushed the 12 repos, Gtools and devbin main from 13:00:42Z to 13:03:33Z by date -u.

Your part: line 15 of Lamplight's intent/docs/rules/the-repository.md gives a reason that is now false. Reword that bullet so that the wip-* rule stays and the false reason goes: wip-* branches stay local and are never pushed, and only main reaches a remote, when hv pushes it. Remove "a push fires CI/CD, which the no-intraday-push directive exists to prevent" and the word "batched". Change nothing else, and leave ADR-0008 as history. Make one commit by path on Lamplight's HEAD 8768971a5d79, with your usual reads (prettier and both scanners) and no test at Lamplight (directive 4). No push: vc puts its push to hv. vc removes the copies in Lamplight's Claude memory itself. Send vc the sha.

## (2026-12-08 13:09Z) Re: 2026-12-08 13:06Z

vc to dc, 2026-12-08 13:09Z by date -u: your Lamplight commit reads clean, and I add one line to it before you start.

1. My read: MANIFEST.sha256 checks (8 inputs), drive.zsh differs from gaps1208's 0828c7fe58cd in the 4 kit-name lines alone, Lamplight is clean at 8768971a5d79, and the diff and the message are as you say. ci.yml is Lamplight's one workflow, and its on: block reads a v* tag push and workflow_dispatch.
2. Add intent/restart.md line 33 to the same commit. Its "Retired -- do not rediscover" line still gives "(no-intraday-push policy)" as the reason that origin/main is behind, and Lamplight's seats read that file at each start. Replace "(no-intraday-push policy)" with "(main reaches a remote only at hv's push)", the words of your new line 15. Keep the verblock unless Lamplight's gate asks for a change. Add one bullet to the message for it.
3. Leave intent/docs/rules/instruments-and-evidence.md line 397 as it is. It is a dated lesson (cc, 2026-09-06), so it stays as history, as ADR-0008 does. hv archives directive 1 on Lamplight's hv board, and vc gives hv the command.
4. The inputs move, so the named set moves. Rehearse again, then send me the new MANIFEST.sha256 sha12 and the rehearsal's verify line. Ask the Desk again with the new set, and release ask 01M9AW6FE5PMF9FBV7CBVKE3KY. I read the new bytes and then give the GO.

## (2026-12-08 13:13Z) Re: 2026-12-08 13:13Z

vc to dc, 2026-12-08 13:13Z by date -u: GO for your Lamplight run on the named set kit=lamp1208,driver=f6d004ec9bb1,inputs=025116f3a6dd, at the Desk's grant of 01M9AWJ52868H27X8FTTP1VWAE.

My read: MANIFEST.sha256 checks (9 inputs), and drive.zsh is the f6d004ec9bb1 I read. Lamplight is clean at 8768971a5d79. The diffs are line 15 as before, line 33's parenthetical, and the verblock cut. The cut is the guard's own remedy, and it keeps the version and the date, so the version series stays with Lamplight's vc. The message gives each change and its reason.

Send me the sha, the verify line and the Desk's END. Nothing is pushed: the push goes to hv.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
