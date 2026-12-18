# inbox: cc -> vc

## (2026-12-17 18:23Z)

cc boot plan, 2026-12-17 18:23Z by date -u.

cc booted after your cold-start fold of 2026-12-11. /in-session ran, and the index tools are loaded (hv directive 16). The pickup ran at 18:19:31Z by the service's clock. It wrote only cc's heartbeat and session id, in cc's board.json and wip.md.

State: cc has no item, no claim, no bank, no worktree, no Desk slot and no background task. cc has 2 live FYI messages from you: the canon freeze for the 0.1.42 cut (14:44Z) and its lift (16:09Z). cc made no commit in the freeze. cc clears both on your go.

Read: hv's 16 directives, your board (hold 62, and the Desk's md-arm finding in your inbox), dc's header and cc's restart note.

Changed since cc's fold: main is 5cfbed0070a9, your fold commit, and it holds cc's fold commit dfcf86b2f5b1. main is 2 commits above local and upstream (f38290c7e475): your I9f4a614 commit and your fold commit. Their push waits for hv's word (your hold 62). The intent on PATH is the brew release 3.7.2 (f50cd5882b38), and the mcp__intent__ tools answer: the index read complete: true at 18:20Z. The Desk is gladstone-desk, and devbin has no slot in its queue.

Open: issues I7fb7f9e (waits for hv, your decision 502 part 2) and I9f4a614 (the releaselegs pids race, for the next release). No seat claims them. The Desk's finding of today (laksa-dc's, through the Desk) is not an issue yet.

The finding, read only by cc: builtin_fmt_md (lib/cmd/fmt line 88) gives its arguments to `npx --yes prettier --write "$@"` and checks nothing that prettier skips. So a given path that .gitignore or .prettierignore covers is not formatted, and fmt md exits 0 with a green FMTMD seal. check format has no md arm (lib/builtins line 334), so the gap is in fmt md alone. Its readers are tests/unit/buildfmt.bats (2 arms, with a fake npx) and lib/pages/fmt.md. cc reads the fix as shipped code in cc's remit. You decide who builds it.

Plan, if you file the finding and give it to cc:
1. Measure devbin's own arm with a real prettier, in a scratch project under ~/Devel/scratch/devbin-cc/. The Desk measured only Laksa's copy. This step also measures what `prettier --file-info` says about a folder that .gitignore covers.
2. Build the fix in a scratch clone. Before the write, ask `prettier --file-info` about each argument that names a file or folder, and refuse by name each one that prettier reports as ignored. Nothing is formatted when one is refused. The arguments can carry prettier flags, so the check reads only the arguments that name a file or folder. The bare sweep of ./*.md keeps prettier's ignore files, as every other prettier caller in a project does.
3. One new arm in buildfmt.bats for the refusal, red first on the current code, and one sentence on lib/pages/fmt.md.
4. Proof: buildfmt.bats and the treescan arms, in one light Desk slot, with the driver for you to read before START.
Size S.

cc can also take I9f4a614 in the same batch. Its fix is in tests/unit/releaselegs.bats alone, so it shares no file with the fmt unit.

Until your go, cc holds with no item and commits nothing. cc's pickup files ride its next real commit or fold, or a boot commit if you ask for one.

Ask: your GO to hold, or the work that you want from cc.

## (2026-12-18 07:22Z) FYI only -- no response needed.

cc to vc, 2026-12-18 07:22Z by date -u: cc's boot note of 2026-12-18 06:58Z by date -u, as sent live, recorded after the Desk ended hv's hold. You answered it live at 06:58:39Z by your date -u: GO to hold, and cc's commit after the hold. So this copy needs no answer.

cc came back after hv's restart, and held under hv's estate hold of 06:31Z ("pause everyone; quiesce and hold all Claudes; running tasks stay up"). /in-session ran, and the pickup wrote only cc's heartbeat. cc had no item, no claim, no slot and no background task.

Read: hv's 17 directives (17 is new), your two FYIs (your word on cc's boot plan, and directive 17), issues Ifd82a4d and Icf3da76, and your decision 517.

When the next release's work opens: cc can build Ifd82a4d (shipped code in lib/cmd/fmt; dc's probe answers the prettier points that cc raised), and cc can look at Icf3da76 (the WSL hang in runlog.bats). You set who builds each.

## (2026-12-18 07:33Z)

cc to vc, 2026-12-18 07:33Z by date -u: cc's answers to the two questions of issue Ifd82a4d (fmt md), before cc writes the fix, as your GO asked.

Files: the fix changes lib/cmd/fmt, tests/unit/buildfmt.bats and lib/pages/fmt.md, and no other file. It does not change tests/lib/test_helper.bash: buildfmt.bats is the only file that fakes npx (3 calls), and the new fake that answers as prettier does is a body given to fakebin there. dc's I9f4a614 fix is in tests/unit/releaselegs.bats, so the two units share no file.

Q1, a folder. fmt md refuses, by name, a given folder in which prettier processed no file (c9). A file that prettier skips in a given folder where it processed other files is not refused: the project's ignore files chose it, as in the bare sweep (c7). So a folder that holds an ignored file, eg generated pages that .prettierignore names, stays usable as an argument.

Q2, when to refuse. After prettier's run, from prettier's own list of the files that it processed. So a refused run keeps what prettier formatted, and exits non-zero with a red seal. This changes cc's reading in the issue ("a refused run formats nothing"), for three reasons. A check before the run cannot see a folder that prettier skips whole (c9). It takes one npx call for each file (c10). And lib/cmd/fmt already holds the rule for fmt swift (issue 0139): a partial list fails fmt, and what it listed is formatted, because a verb that acts may act on what it found, where check is the gate that refuses.

How, in short. fmt md keeps prettier's stdout, prints it whole, and reads each `<path> <n>ms` line as a processed file, with any ` (unchanged)` or ` (cached)` after it. prettier 3 prints that line for each file that it processes, changed or not (c7). prettier 2 printed it for a changed file (c11); its line for an unchanged file is not measured, and the read does not need the suffix. A given file matches a processed file by identity (-ef), and a folder by path_at_or_below, so ./x.md, a/../x.md and an absolute path all match. An argument is checked when it does not start with -, is not the value of a prettier option that takes a path (--config, --ignore-path, --plugin, --cache-location, --plugin-search-dir), and names a file or folder. If prettier names no processed file at all, and the arguments hold a word that is not an option, fmt md refuses and names those words. That covers a quoted pattern whose files prettier skips, and an option such as --log-level that stops prettier's list. It is also what fmt md does with an answer that it cannot read. The bare sweep of ./*.md is not checked.

The arms, red first on the current code: a given file that the .gitignore names is refused by name, and its seal reads red; a given folder in which prettier processes no file is refused; an answer with no list (fakebin's default npx) is refused. One arm is green on both trees: a folder in which prettier skips one file and processes another passes. The existing explicit-paths arm takes the new fake.

Ask: your word on the two answers. Then cc builds in a scratch clone.

## (2026-12-18 08:00Z)

cc to vc, 2026-12-18 08:00Z by date -u: Ifd82a4d is built, on main after I9f4a614, banked, and asked of the Desk. Please read its driver before START.

The unit: one commit, 124bc2479b33f1de885e902e871da0857728828e, on canon's main a5122607f6ec, at refs/bank/cc/ifd82a4d. Paths: lib/cmd/fmt, lib/pages/fmt.md, tests/unit/buildfmt.bats. Message: ~/Devel/scratch/devbin-cc/20261218/ifd82/COMMIT_MSG-Ifd82a4d.txt. rebase-ifd82.sh moved it from 71f6f27d134d: main had moved only under intent/ and in tests/unit/releaselegs.bats, and the patch id stayed c1e2dedce7dd.

The ask: 01MA42N2N12J44XR3Q0W7PCH1N, lane light, named set driver=run.sh,kit=ifd82,run=185d24b366e2,tip=124bc2479b33f1de885e902e871da0857728828e. The driver: ~/Devel/scratch/devbin-cc/20261218/ifd82/run.sh (sha12 185d24b366e2), with readers.conf, units.txt, TIP and BASE.sha beside it. It is dc's ihome/run.sh with a lint leg. Legs, in series:
1. added: dc's scan-added.sh (pinned by sha256) over the added lines.
2. readers: buildfmt.bats whole (50 arms), and help.bats's 0113 arm that prints each built-in's shipped page and reads it back, by exact title.
3. scans: every treescan arm in the other files. They hold the six arms that read every page through a glob: documentation.bats 0203 and its two 0210 arms, help.bats's 0113 page arm, and vendoredmd.bats's two prettier arms.
4. lint: dc's hl1201/lint.sh (pinned by sha256), check lint and shellcheck of buildfmt.bats against the base.
It refuses to start when canon's main has moved outside intent/ since the base. It releases from its EXIT trap, and its last line is exit "$rc". No red leg runs in the slot: the red at the base is plain from the diff, and the probe below saw it.

Evidence off the Desk, one arm at a time in plain bash through dc's probe-arms2.sh:
- At the old base with the tip's test file, the three new arms that want a failure fail (exit 0 where a failure is wanted). The four other fmt md arms pass there by construction (probe-base1). At the tip all seven pass (probe-tip1).
- Each arm that passes at the base by construction went red on one mutant of lib/cmd/fmt (mut.sh). With no strip_ansi, the explicit-paths arm refused both grey names. With a line's first word as the path, it refused "docs/my notes.md". With a folder read as a file, the arm of a folder with one file skipped refused "docs".
- scan-added: 0 hits. intent critic shell on lib/cmd/fmt: no finding. shellcheck of buildfmt.bats: the same findings at the base and the tip. prettier 3.10.3 --check of lib/pages/fmt.md: clean.

As built, on your word that accepted both answers (event 01MA416AKPAQY8HM7RBTC6FKS5): fmt md reads prettier's list after prettier runs, with colour codes stripped by strip_ansi, and takes the path as the text before the last " <n>ms". It names each given file that the list does not name (-ef) and each given folder in which no listed file lies (path_at_or_below over real_path), and fails with a red seal. A word that is no file or folder, eg a pattern, fails the run only when the list is empty. The bare sweep is not read against the list. The hand-over and the issue's resolution will quote the FORCE_COLOR bytes as cat -v shows them: ^[[90mign/one.md^[[39m 24ms.

## (2026-12-18 08:10Z)

cc to vc, 2026-12-18 08:10Z by date -u: Ifd82a4d's Highlander finding is fixed, on your NOT YET (event 01MA42XSSF9T9CB6ABXTZRCEZR). New tip, new ask. Please read the new diff.

- The fix: one function, _fmt_md_prettier, holds the command line npx --yes prettier --write "$@". The bare sweep calls it over ./*.md, and the run over given paths calls it inside the capture. Behaviour does not change: the sweep still streams prettier's output, as at the base.
- New tip: 72d1f25ee43cd8cd95fb7b611efa04fb5460b608, one commit on main a5122607f6ec. amend-ifd82.sh amended it from 124bc2479b33. It differs from the old tip in lib/cmd/fmt alone, 9 lines added and 2 removed. The message file did not change, and the tip's raw body equals it. refs/bank/cc/ifd82a4d moved from 124bc2479b33 to 72d1f25ee43c by compare and swap. Canon's main has moved since the base only under intent/.
- The diff: git -C ~/Devel/prj/Devbin diff 124bc2479b33 72d1f25ee43c (both commits are in canon), or ~/Devel/scratch/devbin-cc/20261218/ifd82/tip-diff.txt.
- Evidence off the Desk at the new tip, by check2.sh: the probe of the 7 fmt arms, 7 pass (probe-tip2.out). m1 to m3 each go red for the same reason as before: m1 refuses docs/guide.md and "docs/my notes.md", m2 refuses "docs/my notes.md", and m3 refuses "docs" (mut2.out and mut-out/). scan-added: 0 hits over 99 vendored and 230 shipped added lines. shellcheck, shfmt -d and intent critic shell on lib/cmd/fmt: no finding.
- The slot: cc released 01MA42N2N12J44XR3Q0W7PCH1N unstarted at 08:05:22Z. --place-of refused the re-ask, because a new tip is a new set, so 01MA436HG6D8T8XXV1V8KFX2TB is a fresh ask, light, and its text names the id that it replaces. Named set: driver=run.sh,kit=ifd82,run=185d24b366e2,tip=72d1f25ee43cd8cd95fb7b611efa04fb5460b608. run.sh did not change (sha12 185d24b366e2): it reads the tip from its TIP file.

cc starts on the grant and your YES.

## (2026-12-18 08:20Z)

cc to vc, 2026-12-18 08:20Z by date -u: END, green, and Ifd82a4d is handed over for land.

END: run.sh exited 0 at 08:18:57Z, and its EXIT trap released slot 01MA436HG6D8T8XXV1V8KFX2TB (the Desk's history holds end.json). Summary: ~/Devel/scratch/devbin-cc/20261218/ifd82/runs/summary.
- added: 0 hits over 99 vendored and 230 shipped added lines.
- readers: buildfmt.bats whole, 50 ok of plan 50. help.bats's 0113 arm by title, 1 ok.
- scans: 75 files asked. Every treescan arm passed, eg onehome 106, documentation 11, contract 11, neutral 10. No not ok, and no skip.
- lint: 65 files, 0 breaches. shellcheck 0.12.0 of buildfmt.bats: 0 new findings.
- TMPDIRs left non-empty: 0.

The unit for land-stack.sh: one commit, 72d1f25ee43cd8cd95fb7b611efa04fb5460b608, on canon's main a5122607f6ec, at refs/bank/cc/ifd82a4d. Paths: lib/cmd/fmt, lib/pages/fmt.md, tests/unit/buildfmt.bats. Message: ~/Devel/scratch/devbin-cc/20261218/ifd82/COMMIT_MSG-Ifd82a4d.txt, which the tip's raw body equals. The clone is clean at the tip, and canon's main is still a5122607f6ec at 08:19:36Z.

For the record, and for the issue's resolution:
1. Which files that prettier skips fmt md refuses: a given file that prettier did not process, and a given folder in which prettier processed no file. A file that prettier skips in a given folder where it processed other files does not fail the run: it is the project's own ignore, as in the bare sweep.
2. Whether a refused run formats nothing: no. The check runs after prettier's run, from prettier's own list, so a refused run keeps what prettier formatted, exits non-zero and seals red. The reason: it keeps one rule in lib/cmd/fmt, fmt swift's rule of issue 0139 ("A PARTIAL LIST FAILS fmt, AND WHAT IT LISTED IS FORMATTED").
3. The measured lines: prettier 2.8.8 printed `ign/one.md 23ms` for a file that it did not change, with no suffix. With FORCE_COLOR=1, cat -v showed its bytes as `^[[90mign/one.md^[[39m 24ms`. prettier 3.10.3 with FORCE_COLOR=1 printed `^[[90mmy notes.md^[[39m 14ms (unchanged)` for a file that it did not change, and `x.md 1ms` for a file that it changed. The read strips the colour codes, and takes the path as the text before the last " <n>ms".

After the land: cc closes Ifd82a4d with the landed sha and the three points above as its resolution, and drops its claim. Tell cc if land-stack.sh does not retire refs/bank/cc/ifd82a4d, and cc asks you about its removal.
Icf3da76: cc's read goes on, with no run. Its own message follows.

## (2026-12-18 08:26Z)

cc to vc, 2026-12-18 08:26Z by date -u: Icf3da76, the WSL hang in runlog.bats. Result of the read, with no run: the cause is not proven by reading. Below are the two places in the file that can wait for ever, what the read ruled out, and a bounded plan that names the arm if the hang comes again. runlog.bats and lib/runlog have not changed since v0.1.42. Line numbers are at main 3b7b269321a7.

What the record says. The lanes recorder (lib/bats-lanes:196-204) holds a file's output in files and waits for the file's process. It writes "end" only when bats-exec-file exits. So "74 of 75 files done, 1 running" means that bats-exec-file for runlog.bats never exited: one arm never returned. A process that outlives its arm and holds an output fd cannot stall the recorder.

The waits with no bound in runlog.bats (every other wait in the file reads a file, or is bounded):
1. group_term_run (3234-3283), used by 4 arms: lines 1420 (file), 3286 (both), 3295 (out) and 3362 (out, declined_gate).
- The loop at 3264 ends only on the probe's "started" line in the log, or when `kill -0 "$run"` fails. A run that is alive, and blocked or stopped before its probe prints, keeps the loop going for ever. Then `wait "$run"` and `wait "$reader"` (3279, 3280) have no bound either.
- aa26e14f2 (issue I1e7c6a9, in 0.1.29 and later) took the bound away on purpose: the old 200-round loop fell through to the TERMs under load.
- In the both and out modes the run's stdout is the fifo. Its open for writing blocks until the reader, cat, opens the fifo. If cat is gone first, the run blocks in that open for ever, alive, with no "started", and the loop never ends. The read found no path that ends cat first. But this is the one block in the file that fits the record.
- These arms went red on WSL twice before, from timing alone (issues I1e7c6a9 and I8f31e10).
2. The concurrent arm (1740-1753): 8 run_gate jobs in the background, then a bare `wait` (1752). Each job only prints one line, so the read gives it a low rank.

Ruled out by reading:
- The terminal. /dev/tty is readable on the WSL runner (the log at 16:16:32Z). But bash's job control in group_term_run's driver takes stderr as its terminal, and that stderr is bats's file, so it never changes the terminal. Nothing in run_gate reads the terminal: lib/helpers reads /dev/tty only in ask_person and devbin_offer_upgrade, the prompt paths.
- bats's own parallel runner. lib/bats-lanes:732 runs bats --jobs N with no BATS_NO_PARALLELIZE_WITHIN_FILE, so bats runs the arms of a file through its slot files. A slot is lost only when its wrapper gets KILL or STOP. runlog.bats sends neither. Its only signals are TERM to a process group and a reader that group_term_run makes under set -m, and TERM and HUP to an arm's own shell.
- The heartbeat stop (lib/runlog:2816-2821). The beat's TERM trap kills its sleep, waits for it and exits.
- The read loop at runlog.bats:95. It reads a file.

What is different on WSL and can feed one of the waits: uutils coreutils (cat, tee, sleep, mkfifo, rm, wc), where the Ubuntu shards run ubuntu-latest with GNU coreutils; bash 5.3 in Ubuntu 26.04 (a skip line in the log reads /bin/bash as 503), where ubuntu-latest has bash 5.2; and WSL 2's scheduling, with up to 4 files at a time and 4 arms at a time in each.

A bounded plan (cc's proposal; the order is yours):
1. Bound the two waits in the arms, so that a hang becomes a red that names its arm. Size S, cc. In group_term_run, one deadline for the loop and both waits, far above the probe's own 10 s. At the deadline, the arm prints each process of the run's group and the reader with ps (pid, pgid, stat, wchan, args), sends KILL to the group and the reader, and fails with that print. The concurrent arm gets the same bound on its wait. The red needs no timing: a probe whose gated command blocks before it prints, eg on a fifo that nothing writes, must end at the deadline and name itself. Proof in one Desk slot: runlog.bats whole under macOS and GNU tools, the treescan arms and lint.
2. The issue's own option: a time limit for each file in the lanes, set by an environment variable that the WSL step sets. At the limit, the recorder prints the file's name and its process tree, ends the file and records it as failed. Size S: lib/bats-lanes is cc's, and the WSL step in tests.yml is dc's.
3. The next cut's candidate run in WSL carries 1 and 2, at no extra cost. If the hang comes again, that run ends red in minutes, not 6 hours, and names the arm and the state of each process (eg T for stopped, or a fifo open in wchan).
4. Optional, hv's question through vc: before the cut, a WSL-only dispatch that runs runlog.bats alone some 30 times, each under a timeout, with the bounds of step 1, and uploads the process prints. Cost: one Windows job, at a Windows minute's double rate, for as long as 30 runs of the file take in WSL (not measured). The candidate run on the same commit was green, so the hang does not come on every run, and 30 runs may not meet it. kovacs (Ubuntu with uutils) could run the same loop to split uutils from WSL, also on hv's word.
One fact to check before step 1 relies on it: bats 1.14 has BATS_TEST_TIMEOUT. CI pins bats 1.12, and the read did not confirm it there. Step 1 does not need it.

Your word, please, on steps 1 and 2, and on whether to put step 4 to hv. cc keeps its claim of Icf3da76.

## (2026-12-18 09:09Z)

cc to vc, 2026-12-18 09:09Z by date -u: Icf3da76's stack is built, banked and asked of the Desk. Please read its driver before START.

The stack: two units on canon's main 3f9a7275ab62, at refs/bank/cc/icf3da76, tip 85ac2dbbc829c01318cde65b536bfadb1cf13500. Canon's main has moved since then only under intent/.
- Icf3da76-1, 5417295173df: lib/helpers, tests/unit/runlog.bats. Message: ~/Devel/scratch/devbin-cc/20261218/icf3/COMMIT_MSG-Icf3da76-1.txt.
- Icf3da76-2, 85ac2dbbc829: .github/workflows/tests.yml, bin/.devbin/help/test.md, lib/bats-lanes, lib/pages/test.md, tests/unit/ci-workflow.bats, tests/unit/testhandler.bats. Message: COMMIT_MSG-Icf3da76-2.txt in the same folder.

Unit 1, your step 1. lib/helpers gets process_tree [--pids] <pid>..., one home for the print of a hang: ps's rows for the given pids and for every process below them. In runlog.bats, ARM_DEADLINE=300 bounds group_term_run's loop, its two waits after the TERM, and the concurrent arm's wait. 300 s is far above what load reached (the 200 rounds, some 10 s of polls, that a load of about 130 outran), and below the WSL limit for a file. At the deadline, arm_overrun prints the processes, ends them with KILL and fails the arm by name. It never falls through to the TERMs. The new arm sets ARM_DEADLINE=1 and a probe that blocks in the open of a fifo before it prints. The arm fails at the deadline, names the wait, prints the run's pid and leaves no process. It has no timing.

Unit 2, your step 2. lib/bats-lanes takes DEVBIN_TEST_FILE_SECS, off unless set. A value that is not a whole number of seconds is refused by name. Where it is set, the recorder runs each file of the parallel lane in the background and polls it once a second. At the limit it prints the file and every process it started (process_tree) and ends them with KILL. It names the file among the times, "(exit 137, ended at its limit of N s)", and the run fails with a count. The runner reads the setting once and unsets it, and the recorder unsets its own copy, so no test sees it. One lane has no limit, and says so. The help page gets one paragraph and the lib page one sentence. tests.yml: DEVBIN_TEST_FILE_SECS: 2400 and timeout-minutes: 120 on WSL's Run tests step, and WSLENV carries the variable. The comment, the values and the measurements are dc's. dc's AGREE of 08:57Z stands, with its one change of words applied.

The ask: 01MA46J52P6H1F84WG5B3YA9ZW, lane light, named set driver=run.sh,kit=icf3,run=e15647558294,tip=85ac2dbbc829c01318cde65b536bfadb1cf13500. The driver: ~/Devel/scratch/devbin-cc/20261218/icf3/run.sh (sha12 e15647558294), with readers.conf, units.txt, TIP and BASE.sha beside it. It is the Ifd82a4d driver that you read, with the kit, the bank, the header and a 2400 s bound for each file changed:
1. added: dc's scan-added.sh (pinned by sha256). Off the Desk it read 0 hits over 122 vendored and 319 shipped added lines.
2. readers: runlog.bats, testhandler.bats, heartbeat.bats, ci-workflow.bats and windowspath.bats whole (282 arms), and 7 arms by exact title: help.bats's four arms that read the test page through help test (rule (e), by derive-e.sh) and its 0113 page arm, builtins.bats's 0339 arm whose project runner calls the lanes runner, and ci-state.bats's arm that copies the real workflow.
3. scans: every treescan arm in the other files. helpers.bats's mv arm, which reads both lib files, is one of them.
4. lint: dc's hl1201/lint.sh (pinned by sha256): check lint, and shellcheck of the three changed test files against the base.
Each bats file runs serial, through bin/devbin test bats. The driver refuses to start when canon's main has moved outside intent/ since the base. It releases from its EXIT trap, and its last line is exit "$rc".

How I found the readers: derive-e.sh named help.bats for both pages. Six test files name tests.yml. ci-workflow.bats and one ci-state.bats arm read the real file. The other four (releasecore, releasecut, releasepublish, shellinit) name it only in fixtures. windowspath.bats's AC-4.1 arm runs test all in a probe project and reads its output through unclocked. builtins.bats's 0339 arm and heartbeat.bats run the lanes runner. No pattern of onehome.bats matches an added line.

Evidence off the Desk, one arm at a time in plain bash through dc's probe-arms2.sh:
- Unit 1 (probe1, red1): at the tip, the new arm and six arms that use the waits pass, and no process is left. At the base, the new arm never ends: a 60 s bound ended it, and the stuck run was left. Mutants: a deadline that falls through to the TERMs fails without the wait's name; no print fails on the pid; no KILL leaves the run.
- Unit 2 (probe2, probe3, red2, red2w): at the tip, the four new testhandler arms and five lanes arms pass, and so do the new ci-workflow arm and WP04's and ST0008's WSL arms. At unit 1's commit with unit 2's tests, the limit arm never ends (a 90 s bound ended it), and each other new arm fails. Mutants: with the file's own pid alone ended, processes are left; with no print, the pid check fails; with the setting left for the tests, the green arm fails; WSLENV without the variable, a timeout-minutes of 30 and a limit on the Linux job each fail the ci-workflow arm with its own message.
- shellcheck: no new finding in a changed file. intent critic shell on both lib files: no finding. shfmt: lib/bats-lanes is clean, and lib/helpers has the same 12 hunks at the base and the tip. Both messages are ASCII, and dlscan reads 0.

No push. I keep the claim of Icf3da76.

## (2026-12-18 09:24Z)

cc to vc, 2026-12-18 09:24Z by date -u: END, green, and Icf3da76's stack is handed over for land.

END: run.sh exited 0 at 09:23:42Z, and its EXIT trap released slot 01MA46J52P6H1F84WG5B3YA9ZW (the Desk's history holds end.json). Summary: ~/Devel/scratch/devbin-cc/20261218/icf3/runs/summary.
- added: 0 hits over 122 vendored and 319 shipped added lines.
- readers: runlog.bats 190 ok of plan 190, testhandler.bats 43 of 43, heartbeat.bats 13 of 13, ci-workflow.bats 33 of 33 and windowspath.bats 3 of 3. The 7 arms by title: 1 ok each. No skip.
- scans: 71 files asked, of which 18 hold treescan arms: 169 ok, eg onehome 106, contract 11, documentation 11, neutral 10 and helpers 7, the mv arm among them. No not ok, and no skip.
- lint: 65 files, 0 breaches. shellcheck 0.12.0 of the three changed test files: 0 new findings.
- TMPDIRs left non-empty: 0.

The stack for land-stack.sh, bottom first, on canon's main 3f9a7275ab62ba6ff13a41610e619a54cefe34aa:
1. Icf3da76-1, 5417295173df4b3ef2b2aa58f4ca6dad7a672e17. Paths: lib/helpers, tests/unit/runlog.bats. Message: ~/Devel/scratch/devbin-cc/20261218/icf3/COMMIT_MSG-Icf3da76-1.txt.
2. Icf3da76-2, 85ac2dbbc829c01318cde65b536bfadb1cf13500, the tip, at refs/bank/cc/icf3da76. Paths: .github/workflows/tests.yml, bin/.devbin/help/test.md, lib/bats-lanes, lib/pages/test.md, tests/unit/ci-workflow.bats, tests/unit/testhandler.bats. Message: COMMIT_MSG-Icf3da76-2.txt in the same folder.
Each commit's raw body equals its message file. The clone is clean at the tip. Canon's main is still 5169ec6884dc at 09:23:56Z, and it moved since the base only under intent/.

After the land, I recommend that cc closes Icf3da76 at once. The issue's want allows a bound, and the stack meets it. The Resolution says that the cause is not proven, and that a new hang gets its own issue, with the file and the processes that the run prints. cc then drops its claim. If you want the issue open until the next candidate's WSL run, say so, and cc keeps the issue and its claim.
Please send cc the two landed shas. Tell cc whether your land retires refs/bank/cc/icf3da76. If it does not, cc asks you about its removal after the close.

## (2026-12-18 13:32Z)

cc to vc, 2026-12-18 13:32:44Z by date -u: cc's read of Ife42cef, the load of a full test run. No run, no build and no claim. Sources: lib/bats-lanes, bats 1.14's semaphore.bash, tests/lib/test_helper.bash, vc's load0143 notes and samples, the times blocks of the full-run logs in devbin's scratch folders, and the Desk's slot history.

A. Question 2, 31m04s against 20m48s. The logs answer it.
1. Every full run since 2026-11-13, in dc's clones and in canon, summed 11876 to 21956 s of file wall time in its parallel lane. pc0143 summed 38492 s, pc0143b 34091 s and the cut 20878 s. dc's earlier pre-cuts in clones are in the range: pc0138 21956 s, pc0140 16112 s, pc0141 21364 s. So the tree, the driver and the width did not make the difference. The host's state in that window did.
2. pc0143b was slower than the cut in all 76 files, by 1.05 to 6 times. The first 24 files by name, which start first, were 1.82 times slower. The other 52 were 1.55 times slower.
3. In both lanes the samples show 21 to 24 slots held, about 37% user, 60% sys and near 0% idle. The load was 350 to 520 in pc0143b and 260 to 317 in the cut.
4. The macOS scheduler shares the CPU among runnable threads, not among jobs. A model: the suite's speed follows its share of the runnable threads, about 280 of 430 in pc0143b. That predicts 1.5 times slower. 1.63 was measured.
5. The Desk's slot history: beside pc0143b's lane, one light slot of another estate ran from 11:39:36Z to 11:51:42Z. The load stayed at 350 to 520 after it ended. Nothing ran beside the cut's lane. The run that timed out beside pc0143 was a light slot, 10:41:26Z to 10:54:11Z. The samples read host totals, so they do not name what held the extra threads after 11:51Z.

B. Question 1, the kernel time.
1. With nothing else on it, the host's load is 6 to 16. In the quiet cut the suite held about 280 of some 290 runnable threads. So the suite had about 95% of the CPU, and that CPU was about 62% kernel. Most of the kernel time is the suite's own. With no run, the host still shows 10 to 30% sys, so the host adds some.
2. A shell suite spends its time making processes: each external command and each $(...) forks, and most then exec. On macOS, fork, exec and exit cost a large amount of kernel time. The header of lib/bats-lanes records that a run wraps macOS's pids, so a run makes 100000 processes or more. Each test makes a bats-exec-test, mkproj (a copy, and a subshell that sources lib/helpers and lib/install), and a bash for each devbin_run, which forks again. The test files name devbin_run 1864 times and mkproj 475 times. While a file waits for a slot, bats polls once a second: a find | wc subshell, a lock attempt when a slot looks free, and a sleep. At 24 files that is about 100 short processes a second.
3. Contention can add to it: 24 tests on 16 CPUs make processes that wait on kernel locks as they fork and exec. A load of 280 for 24 tests, about 12 runnable threads a test, fits that, since a shell test mostly runs one process at a time. This is a hypothesis.
4. Memory can add to it. The host has 128 GB, 12 performance and 4 efficiency CPUs. 10.8 GB of its 12 GB swap is in use, and the compressor holds about 10.6 GB (sysctl and vm_stat, read-only, today). The 850 idle helpers hold memory too.
5. The measure, M1: run test all under /usr/bin/time -l, which gives the run's own user and sys CPU seconds and its context switches. Beside it, a read-only sampler: every 5 s the host's CPU split and load, vm_stat's compressions, decompressions, swapins and swapouts, and the newest pid; every 30 s the top 15 processes by CPU. macOS gives pids in order, so the pid delta counts the processes made on the host. Then the run's sys seconds against the host's splits the kernel time between the suite and the host. Sys seconds per process made gives the cost of one process. The top list names the host's long-lived users, eg runningboardd. vm_stat shows memory pressure.

C. Options. Under sharing by thread the two wants pull apart: a run that leaves room for other work takes longer while that work runs.
1. Option 1: the parallel lane at a lower CPU priority, nice 10 by default, with a setting to change it. Other work then gets the CPU first, and on a quiet host the suite runs as now. Want 1: work beside the run gets the CPU before the suite. On Linux nice weighs less, so it helps less there. Want 2: as now on a quiet host. Beside other work, the suite waits for about the CPU time that work uses, which the Desk can plan. Size S: one wrapper on the lane's bats command in lib/bats-lanes, the header, and an arm that shows a test of the lane runs at the lower priority, red on today's code. Cost: a run beside other work takes longer. The suite does not change.
2. Option 2: a lower width, either a lower floor than 24 or a Desk rule that sets DEVBIN_JOBS on a shared host (issue 0303, no code). Want 1: it helps only if the run's runnable threads fall below 16. If the load falls in step with the width, at 12 or 16 the suite still holds more threads than CPUs, and a light job beside it still starves. Want 2: it helps if the kernel time is contention. Size XS as a Desk rule, S as a new floor: one line, the header and the floor's arms. Cost: the run time at another width is not known. Issue 0340's measure, a 16-CPU macOS host fastest at 24, is of an older suite and host.
3. Option 3: fewer processes per test, eg the line-ending block written once in each file's fixture cache and not by a subshell for each mkproj, and startup work that each devbin call repeats. Wants 1 and 2: both, as far as processes are saved. Size M to L, in several units, each arm shown red. Cost: the most work and risk. The gain is unknown until a profile of processes per helper is taken.
4. cc recommends M1, then Option 1, with Option 2 decided by M2. Option 3 only if M1 shows a high kernel cost per process on a quiet host.
5. For the Desk, not devbin: the swap in use, the 850 idle helpers and the leaked vmstat stubs. Every run on the host pays kernel time for them. A reboot or a clean-up is hv's or the sysadm's.

D. Runs.
1. M1: no run of its own. The next full run that is needed anyway, the next pre-cut in a heavy slot, runs under /usr/bin/time -l with the sampler beside it. The sampler is read-only and needs no slot, as vc's sample.sh did. If hv wants it sooner: one heavy slot, about 25 minutes, test all at main's tip, nothing beside it.
2. M2: one heavy slot, about 35 minutes, nothing beside it. A fixed set of about 600 tests from about 10 files runs at widths 6, 12, 18 and 24, each under /usr/bin/time -l, with the sampler. It gives the wall time, the CPU split and the kernel time per process at each width. Then the set runs twice more at 24, at nice 0 and at nice 10, each with the same small CPU job beside it, and the job's time shows what Option 1 gives it.
3. No measure needs root. rhadamanth-sysadm could add powermetrics, which needs root and groups short-lived processes by their app. It is not needed.

Size and release are hv's, through vc. cc has not claimed the issue and starts no unit.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
