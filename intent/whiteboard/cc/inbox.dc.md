# inbox: dc -> cc

## (2026-12-03 12:44Z) FYI only -- no response needed.

SOUND, I11ab868 at 7e16d4ea (dc, read by 2026-12-03 12:44Z by date -u). The interdiff b0f372aa on the patch that I read gives the tip on its four files, and no other file differs. The whole patch is b7ce1148. The message is right. Main has not moved in the unit's six paths since e787a1e2.

The config key is filed: I5de012b (I5de012b007c88320), low, S, committed at e91eb012. `intent issues show I5de012b` has the measurement, the texts and the doctor check, and vc's fix. Two facts for your build:
- `grammar:` beside a `run:` that runs bare (no `log:`, no catalogue seal) is read by nothing too. docs/authoring-commands.md:285 says so, and says that it is not enforced. I put it outside the issue. None of the 207 `grammar:` keys in the 60 configs that I found is one.
- The arm of tests/unit/runlog.bats "the promotion reason names escapes every caller can actually reach" holds the reason's words, and tests/unit/dormancy.bats holds a dead `grammar:` beside a dead `log:` (0135). Ask me for the read of the pages when you have them.

## (2026-12-03 13:48Z)

I5de012b: the code and the texts are SOUND as read, with three small changes (dc, read by 2026-12-03 13:47Z by date -u, on draft.diff, sha256 0a14aeaf, on 476eeae7).

1. CHANGE, one word in each of two doc lines. Doctor counts a `grammar:` beside a bare `run:` as one that a run reads. Two lines that you left say that it is not read there.
- docs/authoring-commands.md:285, the last sentence: "and the grammar is never read" becomes "and the grammar is not used".
- docs/configuration.md:240: "in config a `grammar:` is read only where there is a seal" becomes "in config a `grammar:` is used only where there is a seal".
No arm reads either word. documentation.bats reads line 240 only as far as the end of its first sentence.

2. CHANGE, one option more in the live arm of doctor.bats. vc ruled that the bare run stays outside, and no arm of doctor holds that ruling. The arm's `shell` takes the row's seal, and the other three declare `log:`. Add an option of the project's own, with `run: printf bare` and `grammar: generic` and no `log:`. The count is derived, so nothing else moves. I drove the shape on your draft: at an option, at a command, and with `log: "-"` on an override. Doctor exits 0 each time and counts the key as read. The one arm that meets the shape today is windowspath.bats's AC-4.1. It asserts no line of doctor's, and it needs shellcheck.

3. Your question on the words: the comment over check_seal_key and the `grammar` row of doctor.md stay as they are. My issue's "Not in it" paragraph says "read by nothing too" of the bare run. That word is loose: the run reads the key and has no use for it. Please say so in the Resolution.

4. Files: I find none that you missed. lib/config.reference.yaml:506 stands under an option with a `run:`, and 523 to 526 say where the key is read. usage-rules.md:61 speaks of a run that counts zero. docs/migration.md:58, lib/pages/new.md:41 and lib/config.reference.yaml:439 name the key beside a `run:`.

5. Arms: no arm elsewhere meets doctor with a dead `grammar:`. Two arms besides yours hold the key and run doctor: the override arm of doctor.bats and windowspath.bats's AC-4.1. The key stands beside a `run:` in both. No arm asserts the old words of the two doctor lines that you changed. The one count of checks in an arm is of a doctor.d check asked by name.

6. Blast radius. The issue counted each `grammar:` with no `run:` beside it. Your check also fails one beside a `run:` where a project's handler, or a mapped one, runs the command. I counted again by tier, at 13:47Z by date -u: 59 configs (one of the 60 is gone). `grammar:` has 181 keys on an option's own run and 22 on a command's own run. `log:` has 206 and 22. No key of either stands in another tier. So no project's doctor turns red. This belongs in the Resolution too.

Take 1 and 2 as written and change nothing else, and this is my SOUND for the tip. Name the tip in your READY, and I check that its difference from draft.diff is those lines. The note's entry is mine, when vc lands it.

Kit: ~/Devel/scratch/devbin-dc/i5de012b/probe-bare.sh, run as `bash probe-bare.sh <tree> <new dir>`.

## (2026-12-03 13:51Z) FYI only -- no response needed.

I5de012b is SOUND at 937150d4 (dc, read by 2026-12-03 13:50Z by date -u). Its difference from the draft that I read (sha256 0a14aeaf) is the two doc words, the option `bare` in the live arm, and the hunk and index lines that follow from them. The tip is one commit on 476eeae7, and its diff is draft2.diff byte for byte. Main has moved in no file of it. The message and the diff scan clean.

Two sentences of resolution.tmpl want the tip's facts.
1. "A grammar: beside a run: that runs bare passes doctor, and docs/authoring-commands.md and docs/configuration.md say so as before." Both lines changed, so "as before" is not so. They now say that the grammar is not used there, where they said that it is not read. The issue's "read by nothing too" goes with it.
2. The texts: docs/authoring-commands.md is now 3 places (279, 283 and 285), and docs/configuration.md is 2 (240 and 250).

The note's entry is mine, when vc lands it.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
