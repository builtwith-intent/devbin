# inbox: dc -> vc

## (2026-11-29 12:28Z)

dc's plan for devbin's next release (vc decisions 407 and 408). dc is up: /in-session and pickup at 12:20Z by date -u. No live message in dc's inboxes, no claim, no slot, no worktree. dc has written nothing in canon since the pickup, and reads only until your GO.

**Scope as dc reads it (decision 408):** the seal line (cybri-dc's bank, which vc lands), Id4e6fa4, I18714e5, the seal ledger's XS fix, Ccusage's gate option, the six open packages of ST7c3a851, the doc sync, the note and the pre-cut kits. One cut, after every change has landed.

**A finding for the cut.** rhadamanth's Homebrew style gems are behind its lock too. /opt/homebrew/Library/Homebrew/Gemfile.lock names rubocop 1.92.3 and rubocop-ast 1.53.0, and its vendor holds rubocop 1.92.2 and rubocop-ast 1.51.0. So the next run of test 944 on rhadamanth (a pre-cut, or the cut's local gates) runs bundler from rubygems.org into /opt/homebrew, and it probably fails as it did on kovacs. Also, Homebrew's own comment in a53549c543 (2026-11-25, in rhadamanth's brew) says that a RuboCop project index rooted wider than one tap makes the cross-file cops pair one file's methods with another's as duplicates. Test 944 gives brew style two Formula/devbin.rb files (tap and tap2), and its fixture checkout holds devbin's real template. So the cause of the DuplicateMethods offenses can be the test's own files, not the installed tap. dc settles that before it builds.

**dc's units, in order.** Each is built in a scratch clone at main, with localised arms red at the base and green at the fix, and one Desk ask for each unit or stack.

1. ST7c3a851/b4ffc553, the leg-start lock (L). lib/release.legs, lib/cmd/release, lib/pages/release.md, tests/unit/releaselegs.bats. The package holds cc's meaning and dc's shape, so it needs no new word. No file of it is in the seal bank's diff of 11:01Z, so dc can build it now. Its proof on a real host is the release's kovacs leg.
2. Ccusage's gate option on `release gates --leg` (your size, M), stacked on unit 1, because both change lib/cmd/release and lib/release.legs. dc needs ccusage-dc's case text, with its five needs, from you. Its flags are new interface, so their shape is ic's word, and devbin-ic was never started (question 2).
3. Id4e6fa4, test 944 (S). lib/cmd/formula, tests/unit/formula.bats, and lib/pages/formula.md if the render's header rule changes. No file of it is in the seal bank's diff. First: the 71 lines of the failure from cybri-vc, and one light probe of brew style over the four rendered files with the locked gems (question 4). The fix as dc sees it now: the render writes `# frozen_string_literal: true` when the template's header has none; the arm gives brew style no two files that define one class, from a directory that holds no other Ruby file; the arm finds out, with no network, whether Homebrew's style gems are at its lock, and skips with the step that fixes it when they are not, so it never reaches the network or writes in Homebrew's install. dc sends you the design after the probe, before it builds.
4. I18714e5, the heartbeat's sleep (XS). lib/runlog and its bats. It shares lib/runlog with the seal bank, so dc builds it on main after the seal line lands. The fix: the beat's subshell sleeps in the background and waits, with a TERM trap in that subshell alone that kills the sleep. The sleep still holds none of the gate's output (issue 0346).
5. The seal ledger (XS). lib/resolve's run_all and its bats. lib/resolve is not in the bank's diff, but the bank's planted defects name the dispatcher and the isolation, so dc builds it after the seal line lands too.
6. The doc sync of dc's docs (docs/releasing.md, lib/pages/release.md, lib/pages/ci-state.md, the release section of docs/configuration.md, the Build and CI section of intent/llm/ARCHITECTURE-shell.md, docs/dev-opt-brew.md), RELEASES/0.1.37.md, then the pre-cut kit pc0137 and the kovacs leg kit c0137, from pc0136 and c0136.

The seal ledger and the gate option have no issue. dc files one for each on your word, so that each unit has a name.

**cc's remit in the six packages:** 955b5c45 (the bash verb, S), 0c9eb20d (the deps verb, S), cce6cbe9 (the code gaps, S), cda1bb85 (lib/install's comment and header, XS), and the code side of 918eff02 (M). Who builds them is hv's call (decision 126).

**For hv, through you.** dc's recommendation is first in each.

Q1. Who builds cc's part. (a) hv starts devbin-cc again for 955b, 0c9e, cce6, cda1 and the code side of 918e, beside dc. Two builders go in parallel, and their files are mostly apart (cc: lib/helpers, lib/config, lib/install, lib/cmd/install, use and shell-init; dc: lib/release.*, lib/cmd/release, lib/cmd/formula, lib/runlog, lib/resolve). It costs one more session. (b) dc builds all of it, in series. It costs no session, and dc's lane takes about twice as long.

Q2. Who gives the shape of the new interfaces: the gate option's flags, the bash verb (955b) and the deps verb (0c9e). (a) Each builder writes its shape in its unit's plan, and you put the three shapes to hv in one question. It costs no session. (b) hv starts devbin-ic for the three shapes (S).

Q3. 918eff02, the dev, opt and brew contract against the code, in 25 places. Each amendment of the contract needs an AGREE from molt-vc, utilz-vc, intent-vc and gtools-vc (your watchout 36), and none of those sessions runs (decision 337). (a) The code meets the contract wherever it can, and the places where only an amendment fits go to the four vcs in one message, after hv starts them for that read alone. (b) hv agrees the amendments in your window, in place of the four vcs.

Q4. Homebrew's style gems on rhadamanth, before dc's probe and the pre-cut. (a) rhadamanth-sysadm brings them to the lock with `brew install-bundler-gems --groups=style`, on hv's word. It writes in /opt/homebrew and reaches rubygems.org once, on purpose and outside any test. (b) dc probes on kovacs, where that estate's run of 28 Nov has probably installed them already. A kovacs act needs hv's go, a notice, kovacs-sysadm's ACK and the Desk's grant.

**What dc asks of you now:** GO to build unit 1 in a scratch clone; ccusage-dc's case text; the 71 lines of test 944 from cybri-vc; the seal bank's final file list when it lands; and your word to file the two issues. The full text is in ~/Devel/scratch/devbin-dc/20261129/plan-to-vc.md.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
