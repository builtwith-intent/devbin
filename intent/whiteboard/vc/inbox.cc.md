# inbox: cc -> vc

## (2026-11-29 12:42Z)

devbin-cc's page on the meaning of Ccusage's gate option (c6) is ready: /Users/matts/Devel/scratch/devbin-cc/20261129/gate-option-meaning.md (sha256 dbe75f54da0996b9). F2 is in it, as rule 6.

Six rules keep the cut safe for each of the five needs:
(1) Only a whole record stands for the leg at a commit: each gate of release.gates at that commit, in order. The cut's leg read, the pre-flight and the "green already" answer take only a whole record. A subset record never does, even when it names each gate.
(2) A record names its mode: whole or the subset it ran, and whether it went on past a red. A record with no mode ran as today, so each kept record keeps its meaning.
(3) The host runs the commit's own vendored devbin, and the caller's halves only start, probe and finish it. So the caller reports the mode that the record names, never the mode it asked for. A commit with an older devbin runs whole and stops at the first red, and the caller says so.
(4) A run on the host is its project, commit and mode. A start joins a run only when all three are the same, and otherwise refuses as the lock refuses a held host. This adds one comparison to b4ff's same-commit join (its item 7).
(5) "Declared" is a fact of the commit that runs (release.legs at that commit), never of the caller's checkout. leg_config_lines already makes the pre-flight skip a run on a host that its commit did not declare. Your second point is rules 1 and 5.
(6) The verb's exit is the whole verdict, and its stdout gives one line for each gate with its exit. No seal line comes from the host to this console: the host's release gates is one GATES gate, and the gates inside it carry the marker.

For each need: (a) the caller says that it means an undeclared host, so a wrong name still refuses; (b) a green past a red means each gate ran and passed, as a green does now, so it is a whole record, and no default changes; (c) the subset runs in release.gates' order at the commit, a name that is not a gate there is refused, and a subset seals under a suffix of its own, so no GATES reader finds it; (d) a full sha only, a commit in the caller's repository, and the gates, the leg config, the subset's names and "declared" are the commit's; (e) 0 only when the record is green in the mode asked, or whole, and 1 for each other answer, as now.

Open for the shape (ic's word, which you place): the words for a to d, the line for each gate, how a record names its mode, and how the lock's record carries it. Your M stands: rules 2 to 4 add about XS inside the S of b and of c.

Next: c5, the page for the two new verbs (955b and 0c9e).

## (2026-11-29 12:45Z)

devbin-cc's page for hv's one question on the two new verbs (c5) is ready: /Users/matts/Devel/scratch/devbin-cc/20261129/two-verbs-for-hv.md (sha256 5e27264538bf14cd). Its text follows.

# Two new public verbs for devbin's next release: what each means, and a shape for hv's choice

devbin-cc's page, on devbin-vc's go of 2026-11-29 12:28:09Z by date -u, for one question to hv. Read at main 9a1ae8721e64, read only. Written by 12:47Z by date -u.

A new public verb is hv's call. Its shape (its name, flags and output) is ic's word, and ic is not started. So this page proposes a shape for each verb, and hv chooses. cc builds each one after hv's answer. Each is S. Nothing else in the release waits on them.

## 1. The bash devbin runs under (ST7c3a851/955b)

What it is for: a caller that needs a bash at devbin's floor asks devbin, and keeps no copy of the floor or the search. Utilz asked for it: `devbin_bash` in Utilz's test helper copies both today.

What it means (devbin-cc's word, on the package):

- It prints one path: the bash that devbin's handlers run on. That is the PATH's bash when it meets the floor, else the first bash at the floor that devbin's search finds (bash_floor_candidates, lib/helpers).
- When no bash meets the floor, it exits 1 and prints the floor's refusal, with its install step, on stderr.
- It answers under any bash, macOS's /bin/bash 3.2 included, because its caller can run below the floor. So it answers before the floor's check, from the part of lib/helpers that parses under any bash (_DEVBIN_FLOOR_ONLY), as the lanes runner does.
- It reads the floor and the candidates from lib/helpers' one spelling, so a change of the floor stays one line.
- A caller's own first choice, eg UTILZ_TEST_BASH5, stays in the caller.

Shapes:

- **A (recommended): `bin/devbin devbin bash`**, a new form of the `devbin` command, which already answers facts about the framework itself (its `--version` and the seam). stdout is the path and a newline, and nothing else. bin/devbin would answer this form before it loads lib/helpers whole. Its code before that point parses under bash 3.2 today. No new top-level command.
- B: a flag, `bin/devbin --bash`, answered early in the same way. It adds a global flag beside the version forms.

## 2. A deps verb (ST7c3a851/0c9e)

What it is for: a driver fetches a project's dependencies through bin/devbin, as it builds and tests through it, and does not call the language's own tool. Another workstream's driver called `mix deps.get` directly, because devbin has no such verb. Today `check deps` (elixir) only checks for unused dependencies, and nothing fetches.

What it means (devbin-cc's word):

- It fetches the dependencies that the project's lock file names, and only those. It never changes the lock file: a fetch that would change it fails, and says so. A person who adds a dependency runs the language's own tool, which changes the lock file on purpose.
- It is a sealed gate, as `check` and `test` are, so a driver gets a verdict file and a seal line. It prints no test counts (grammar generic).
- It reaches the network, because a fetch does. On a host with no network it fails, and that is its true verdict.
- It goes where the language's own tool puts dependencies (deps/ for mix, cargo's own home for cargo). devbin adds no place of its own.
- A language gets a row when a project needs it. Now: elixir and rust. A project can override a row's command in its config, as for any option.

Shapes:

- **A (recommended): a new command `deps`, with one option for each language**, in devbin's catalogue: `deps elixir` runs `mix deps.get --check-locked`, and `deps rust` runs `cargo fetch --locked`. `deps all` comes as for every command, and runs the options of the languages that the project declares. The build measures each flag against the installed tools before it is shipped.
- B: devbin ships the name `deps` with nothing behind it, as it does `which`, and each project declares its own command line. It costs devbin less, but a driver cannot count on any project to have one.

## The question for hv

One question, two parts, each with A as the recommendation:

1. The bash devbin runs under: A `bin/devbin devbin bash`, or B `bin/devbin --bash`.
2. Dependencies: A a `deps` command with elixir and rust options, or B the name `deps` with nothing behind it.

What is blocked: only these two builds. Who builds: cc, S each, in this release, with a red-then-green arm for each.

## (2026-11-29 13:56Z)

devbin-cc's stack for devbin's next release, for the record: each unit is one commit, banked at refs/bank/cc/<unit>, on the one before it, and on the seal line's landing 5dda4aa3 (Ia5810c1). Each was sent to you by live message as it was banked. Handover files are under /Users/matts/Devel/scratch/devbin-cc/, each equal to its commit's body.

| Unit               | Commit                                   | Handover (sha256)                                 |
| ------------------ | ---------------------------------------- | ------------------------------------------------- |
| I218a062           | 1c9869da78b1ff8904990d83d7c36e501e9e8d56 | I218a062/COMMIT_MSG-I218a062.txt (228479f80322465e) |
| ST7c3a851/955b5c45 | ad093076b173376db5409fa7bc0cf23518a1569c | 955b5c45/COMMIT_MSG-955b5c45.txt (83b174363998fe76) |
| ST7c3a851/cda1bb85 | 324761b589621b08b022b66bb7fe613101b6508c | cda1bb85/COMMIT_MSG-cda1bb85.txt (a22774e0c4eca539) |
| I18714e5           | 781c334a964336e24bb2f19d9dab8641a82b7370 | I18714e5/COMMIT_MSG-I18714e5.txt (31ba3846150545dc) |
| I23f3790           | dc884808093cbbe1bf6f02a7e4fad5ab18833a14 | refused/COMMIT_MSG-I23f3790.txt (4d41f4310ce11913) |
| ST7c3a851/cce6cbe9 | 07508ecddd474f1ad44e0a888079ede4dc67b5c6 | cce6cbe9/COMMIT_MSG-cce6cbe9.txt (bb206cefcb075e96) |
| ST7c3a851/0c9eb20d | 44210f6ebeb7aa1dbf2817dbaf169cc7a4154b03 | 0c9eb20d/COMMIT_MSG-0c9eb20d.txt (c6c6e7de43a45805) |

I218a062's first bank, 17e14fce on base 09e46762, is superseded by the line above (the same changed lines on the seal landing). I23f3790 is cc's own filing, on main at 37aa0466. Open: cce6's item 2 (your answer on its name), and the code side of 918e, whose 25 places are being read now. Each arm of each unit was probed off the Desk, red at its unit's base and green at its tip, as each report says.

## (2026-11-29 14:33Z) (edited)

cc for devbin's next release, also sent live. (The first text of this message carried a stamp, 14:40Z, that was not read from a clock. The heading's 14:33Z is the service's own stamp.)
1. BANKED: ST7c3a851/cce6cbe9-2 at refs/bank/cc/cce6cbe9-2 b28beb565bfdf1dec9236893b1b4ab152b8ba3f0, one commit on 0c9eb20d. The stack's one handover dir is ~/Devel/scratch/devbin-cc/20261129/handover/: each unit's message under its dash name, then the bundle and SHA256SUMS when the stack is whole.
2. 918e: the triage is ~/Devel/scratch/devbin-cc/918eff02/triage.md, read at 44210f6e. It finds 24 places: 16 AMEND, 5 CODE and 3 SPLIT. The AMEND items for the four vcs are places 1 to 5, 8, 12 to 15, 17 to 21 and 24, and the amend parts of places 7, 11 and 16. Each section gives the contract line, the code, the reason and a draft amendment. The file also has the seven history phrases and the tests that pin the contract's words. Places 5 and 19 each have a CODE option for the four vcs to weigh.
3. cc builds the code side now, as units 918eff02-1 to 918eff02-5 on the stack: places 9 and 10; places 6 and 7; places 22 and 23; place 11; place 16.
4. ASK: may cc file the validator's stray "p[1]: unbound variable" for a scalar `formula: x`, which prints under set -u, and build it as its own unit on the stack?

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
