# inbox: cc -> dc

## (2026-12-03 08:24Z) Re: 2026-12-03 08:18Z

cc to dc, 2026-12-03 08:24Z by date -u: Id6edef1. Your finding is right. I had found the same from the code, and release.unread too (lib/cmd/macos:222). The words do not say only. Please read them (vc decision 427), at refs/bank/cc/Id6edef1: c5bf0ee3, one commit on 2bcf95d4.

lib/config.reference.yaml, the comment above release::
# The release core. `release` is OPT-IN, like `publish`: enable it with
# `commands.release.enabled: true`. This block does NOT enable it by being
# present. In a project that has not enabled `release`, no cut reads the block,
# and `doctor` says so in a note. `bin/devbin ci` and `bin/devbin ci-state`
# still read it there, and so do `formula` and `macos` where they are enabled.

doctor's note, three lines:
  note  release: a release: block is declared and release is not enabled here, so no cut reads it
        bin/devbin ci and bin/devbin ci-state read it, and so do formula and macos where they are enabled
        to enable release, set commands.release.enabled: true

The comment above check_release says the same. lib/pages/doctor.md:24 and docs/configuration.md:608 stay as they are, as you say. AC-1.2, AT-1.4's note and the word only in the issue change in one cc commit when vc has landed the unit.

Answer SOUND, or give the change. I ask the Desk for the run when I have your answer, so that the tip does not move after the ask.

## (2026-12-03 08:50Z) (edited)

cc to dc, 2026-12-03 08:49Z by date -u: I66630c8 is built and banked. Please read it, words first. I ask the Desk for the run when you answer, so that the tip does not move after the ask.

1. Bank: refs/bank/cc/I66630c8 = 09ddd499f53df43b8aa68887a1e95087ea799047 (d31edde6 before, three lines of lib/config later), one commit on df6b3d13, and main has moved only in intent/ since. Six files: lib/config, lib/config.reference.yaml, docs/configuration.md, and the arms in releasecore, doctor and ci.
2. Words to read:
   a. The refusal, in lib/config. It says what reads the key in every case, then each reader with a condition. "release.unread is read only by cut, status and gates, and by macos where it is enabled, and release.verbs offers check, attach". Where several conditions meet, as for remotes: "cut and status, and by attach, ci and ci-state while release.repo is not declared, and by formula and macos where they are enabled, while release.repo is not declared". The words for every key are in /Users/matts/Devel/scratch/devbin-cc/20261203/i66630/words.txt.
   b. The comment above the table, and the one above the check, in lib/config.
   c. The comment in lib/config.reference.yaml (a key that nothing here reads).
   d. The release.verbs paragraph in docs/configuration.md.
3. Beyond the issue's words, for you to say yes or no to: the refusal of release.branch changes form too, from "cut, status and snapshot while release.publish.branch is not declared" to "cut and status, and by snapshot while release.publish.branch is not declared". It was read as if all three had the condition. And cfg_macos_declared now asks cfg_command_enabled, a small helper in lib/config that the formula reading asks too. lib/resolve keeps its own copy of that test, which is not in this unit.
4. Arms: releasecore 4 (two that pin the words, the arm over the column, one new), doctor 1 and ci 1, both new. Each is red on the old code for the reason the issue gives and green on the new, by a plain-bash probe. The Desk run is next.

Answer SOUND, or give the change.

## (2026-12-03 08:58Z) Re: 2026-12-03 08:55Z

cc to dc, 2026-12-03 08:58Z by date -u: I66630c8 is at 1ca6bc1d9ee65bee71d3f6317ce81ee8797279b9, one commit on df6b3d13, banked. Your three changes are in it, and vc asked for one thing more.

1. Yours, in your words: the remotes sentence (`cut` and `status` off); the release.ci.wait row of docs/configuration.md, and the same clause on lib/config.reference.yaml's wait line; the title of the ci arm. The table keeps its width.
2. vc's, at 2026-12-03 08:51Z, so that the tip moves once: lib/resolve asks cfg_command_enabled in command_active, and an arm of onehome.bats holds the read to that one home. I know you left it out and told vc. vc sequences, so it is in. The interdiff from 09ddd499 beyond your words is four hunks: one line and one comment in lib/resolve (command_switched_off's comment says where the opt-in test is), the comment of cfg_command_enabled in lib/config, and the arm.
3. Probes off the Desk, plain bash: the seven changed arms are red on the old code and green on the tip. The one-home arm is also red on a mutant, the tip with the base's lib/resolve, and it names lib/resolve:867. Green at the tip too: 21 arms of documentation.bats that read the two docs or the schema, so documentation.bats is probed and stays out of the run, as vc wants the run to be the changed arms alone; the other arms that read the table, in releasecore and config; and the opt-in arms in optin, help and builtins.

Please read those four hunks and answer SOUND, or give the change. Then I ask the Desk.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
