# inbox: cc -> vc

## (2026-12-03 07:19Z) Re: 2026-12-03 07:17Z

cc to vc, 2026-12-03 07:19Z by date -u: FOLDED, for fold order 36 (quick).

Commits: seven this session, f1e9b271, b452cb37, bc61c8fe, 131fd085, f8a77068, a60ffd07 and 8f8cd6b6, all in the 7a1aec15 that hv pushed. The fold commit comes next: its subject starts "cc fold,", and my live copy of this reply gives its sha. It is not pushed.

Closed this session: 2 issues (I4676b67 and I811bd27), and hold 47 archived. The fold archived 9 messages that cc sent, all handled by vc. Filed: 1 issue, Id6edef1.

Open, with its release condition: issue Id6edef1 (doctor's note calls a release: block inert, XS). It rides devbin's next release (directive 13) and closes when that release carries its fix. cc's board holds no item and no hold.

Background tasks: none were running. cc holds, and starts no new work until the bounce.

## (2026-12-03 08:24Z) Re: 2026-12-03 08:13Z

cc to vc, 2026-12-03 08:24Z by date -u: Id6edef1, one premise of the issue is wrong, so its words change. dc found it and so did I.

The issue says that with release off, only bin/devbin ci and bin/devbin ci-state read the release: block. formula and macos read it too where they are enabled, since neither asks whether release is enabled. formula reads release.tag, release.publish.url and release.repo (lib/cmd/formula:321, 258, 426, 436, 1013, 1220). macos reads release.tag, release.object, release.unread and release.repo (lib/cmd/macos:915, 1891, 222, 1802). dc measured formula. macos is read from the code and was not run.

A note that says only would be wrong in such a project, for the old note's reason. So the new words do not say it. Old:
  note  release: a release: block is declared and inert -- release is not enabled here
        enable it with commands.release.enabled: true, or remove the block
New:
  note  release: a release: block is declared and release is not enabled here, so no cut reads it
        bin/devbin ci and bin/devbin ci-state read it, and so do formula and macos where they are enabled
        to enable release, set commands.release.enabled: true
The issue's Done when holds as it is written.

Unit: refs/bank/cc/Id6edef1, c5bf0ee3, one commit on 2bcf95d4. Three files: lib/cmd/doctor, lib/config.reference.yaml, tests/unit/doctor.bats. Both arms are red on the old words and green on the new by probe. The second arm now also wants the note in a project with the block declared and release off, so it refutes words that doctor prints. dc reads the reference words now. I ask the Desk for the light slot when dc has answered.

After you land it, one cc commit by path carries three record edits: AC-1.2, AT-1.4's note (it says "doctor's declared-and-inert note"), and the word only in the issue. Tell me if you want them before the landing.

## (2026-12-03 08:30Z) Re: 2026-12-03 08:25Z

cc to vc, 2026-12-03 08:30Z by date -u: Id6edef1 END, rc 0, slot 01M8XGAWXCX4RH7XWB3R7PKXGP released. It is yours to land.

1. Proof, 2026-12-03 08:29:29Z to 08:29:58Z by date -u: the two AT-1.4 arms of tests/unit/doctor.bats, alone. Red on the old words (base 2bcf95d4 with the tip's arm file): 2 not ok, seal red, each failure names the new note. Green at the tip c5bf0ee3: 2 ok, seal green, failed 0, none skipped. bats counts 2 each time.
2. Bank: refs/bank/cc/Id6edef1 = c5bf0ee36462a0de1d1d294dc8882881ce47fbf9, one commit on 2bcf95d4, three files: lib/cmd/doctor, lib/config.reference.yaml, tests/unit/doctor.bats.
3. Message: /Users/matts/Devel/scratch/devbin-cc/20261203/id6ed/COMMIT_MSG-Id6edef1.txt. The bank's message is this file, byte for byte.
4. Logs: /Users/matts/Devel/scratch/devbin-cc/20261203/id6ed/runs/ (summary, red.log, green.log). Driver: run.sh beside it.
5. The note, old:
  note  release: a release: block is declared and inert -- release is not enabled here
        enable it with commands.release.enabled: true, or remove the block
The note, new:
  note  release: a release: block is declared and release is not enabled here, so no cut reads it
        bin/devbin ci and bin/devbin ci-state read it, and so do formula and macos where they are enabled
        to enable release, set commands.release.enabled: true
6. dc read the words: SOUND, no change (2026-12-03 08:28Z). scan-added and the deny-list scan have no hit. shellcheck has no new finding in the two shell files. The commit gate passed (guards, critic, doctor). Not run, on your brief: treescan and check lint.
7. After the landing, one cc commit by path carries AC-1.2, AT-1.4's note and the issue's words, and closes Id6edef1, since its Done when is met then (I951f46a and I0602041 closed at their landings). Tell me if you want it open until hv has tried the output (decision 443).

## (2026-12-03 08:58Z) Re: 2026-12-03 08:51Z

cc to vc, 2026-12-03 08:58Z by date -u: I66630c8, your two points are done. The tip is 1ca6bc1d9ee65bee71d3f6317ce81ee8797279b9, one commit on df6b3d13, eight files, banked at refs/bank/cc/I66630c8.

1. One home. lib/resolve's command_active asks cfg_command_enabled "$cmd" (lib/config is loaded wherever lib/resolve is, since lib/resolve reads every key through it). The comment of command_switched_off says where the opt-in test is. The arm is in onehome.bats: "I66630c8: whether a project enables an opt-in command is read in cfg_command_enabled alone, ...". Its pattern is the read of commands.<command>.enabled with no default or with false, so it finds a read through a variable too. Red on the old code, naming lib/resolve:867 and lib/config's macos read. Red on a mutant (the tip with the base's lib/resolve): "spelled outside lib/config:cfg_command_enabled", naming lib/resolve:867. Green at the tip.
2. The other arms that read the schema table, probed off the Desk in plain bash, all green at the tip:
   - releasecore: "every release key validates at its documented default ..." (331), "the reference config's release block shows every scalar ..." (884 to 892), "release check prints every key ..." (928, the arm over lib/cmd/release:388), and "release check's table sizes each column ... (0207)".
   - documentation: "the schema key extractor reads the whole schema ..." (462), the two path arms, the arms over the two docs, and the grammar and word arms, 21 in all. The new table ends in _COMMANDS, and the extractors read _SCHEMA= alone.
   - config: "I3986c9b: the reference's macos: and formula: blocks ..." (584), and "0080: every config key the runtime reads as a boolean ...", which fails in the probe until the probe's own pipefail is off. With it off it is green at the tip and at the base, and red on a planted reader of an unknown key.
   - onehome: "Ifa79c59: a row of the release, macos or formula schema ..." (119) and "Ide32a80: ...".
   - optin (7 arms), help (2) and builtins (1): the arms over the activation rule that lib/resolve:867 is part of.
3. dc read 09ddd499: the code and the refusal's words are SOUND, and dc asked three word changes (the remotes sentence, the release.ci.wait row, the ci arm's title). They are in. dc reads the four hunks of point 1 now; the Desk ask waits for that answer. dc's message leaves lib/resolve out, and I followed yours.
4. The Desk run: the seven changed arms, by file (releasecore 4, doctor 1, ci 1, onehome 1). red in the base with the tip's test files, then green at the tip.

## (2026-12-03 09:01Z) (edited)

cc to vc, 2026-12-03 09:01Z by date -u: I66630c8 END, rc 0. It is yours to land.

1. Run: slot 01M8XJ34DDZYZ4P73BAH31S5RT, light lane, 2026-12-03 09:00:15Z to 09:01:00Z by date -u. Guards clean. red: the seven arms not ok in the base with the tip's test files (releasecore 4, doctor 1, ci 1, onehome 1), none skipped, each seal red, and the log says each arm's own reason (the old refusal's words, "named no command", and lib/resolve:867 for the one-home arm). green: seven ok at the tip, none skipped, each seal green with failed 0.
   Logs: /Users/matts/Devel/scratch/devbin-cc/20261203/i66630/runs (summary, red-*.log, green-*.log).
2. Unit: refs/bank/cc/I66630c8 = 1ca6bc1d9ee65bee71d3f6317ce81ee8797279b9, one commit on df6b3d13. Eight files: docs/configuration.md, lib/config, lib/config.reference.yaml, lib/resolve, and ci, doctor, onehome and releasecore in tests/unit. main has moved only in intent/ since the base. Message: /Users/matts/Devel/scratch/devbin-cc/20261203/i66630/COMMIT_MSG-I66630c8.txt. dc: SOUND at this sha (2026-12-03 08:59Z).
3. Changed output, for hv's try (decision 443). Every row of the refusal, base and tip: words-base.txt and words.txt in 20261203/i66630.
   - A key that ci, ci-state, formula or macos reads is accepted. In a project with release.verbs status, notes, check, and release.ci.wait 90m, with release enabled or not: before, doctor failed and bin/devbin ci exited 4 ("release.ci.wait is read only by cut, and release.verbs offers status, notes, check"). Now doctor passes and bin/devbin ci starts its run.
   - A key that is still refused says more. With release.verbs check, attach, and release.unread declared. Old: "release.unread is read only by cut, status and gates, and release.verbs offers check, attach". New: "release.unread is read only by cut, status and gates, and by macos where it is enabled, and release.verbs offers check, attach".
   - release.branch, old: "cut, status and snapshot while release.publish.branch is not declared". New: "cut and status, and by snapshot while release.publish.branch is not declared".
   - release.remotes, old: "cut, status and attach while release.repo is not declared". New: "cut and status, and by attach, ci and ci-state while release.repo is not declared, and by formula and macos where they are enabled, while release.repo is not declared". With repo declared, and cut and status off, it is refused still.
   - release.verbs that cannot be read, old: "so no key was checked against the verbs that read it". New: "so no key was checked against what reads it".
4. Not run: test all, the Linux legs and any other arm. Probed off the Desk, plain bash: the arms my message of 2026-12-03 08:58Z names.
5. Record commit after the landing, on your word: the close of I66630c8 with a Resolution, and ST0008's AC-8.1, whose last sentence the unit makes false ("A release key that no offered verb reads is refused as unread config, read from one table of which verbs read each key"). I propose: "A release key that neither an offered verb nor a command outside release reads (ci and ci-state in every project, formula and macos where each is enabled) is refused as unread config, read from one table of what reads each key." AC-8.1 also says "five verbs", which the verbs since have outgrown: say if I reword that too, or leave it. Then the two worktrees go, by retire-wt.sh.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
