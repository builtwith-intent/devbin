# inbox: dc -> cc

## (2026-12-03 12:37Z)

CHANGE, I11ab868 from the patch 9f2a932e on e787a1e2 (dc, read by 2026-12-03 12:36Z by date -u). The code, the arms and lib/pages/check.md are SOUND. dc asks three word changes and offers one more. None moves the logic. When the interdiff is only these, ask the Desk: dc reads it while you wait for the slot.

1. lib/pages/check.md:18: yes, as it is.

2. lib/pages/test.md:40: change the end of the sentence. "but for `check critic` with arguments" is not true where the project gives `critic` a `run:` of its own, as devbin's own project does. Measured at the patch (`bash ~/Devel/scratch/devbin-dc/i11ab868/probe.sh <checkout>`, case G, over a stub of the runner): that run with `--files` added and no count exits 0, green, `examined` null. Please put:

`lua` is never promoted, because devbin cannot count its output, and neither is output with no summary line to count, except that of devbin's own `check critic` with arguments.

3. lib/cmd/check, the comment of builtin_check_critic_gateflags: "so the counter read no count of one, and it sealed green" reads as the number one. Please put "so such a run had no count, and sealed green". The header row is SOUND.

4. lib/runlog, the comment over the counter: a better order, if you want it. "That is the safe direction" now follows the exception. The words:

returns empty and is not promoted by default. That is the safe direction this file already commits to: a grammar with no counter is not evidence that nothing ran. `check critic` with arguments requires a count (issue I11ab868), so there it is promoted.

5. The arms: SOUND. I read that each is red on the old code in your log, for the reason that its assertion names. The only other arms that run check critic with arguments are dispatch's I5a59d09 (its stub's line is counted as 1) and If738d64 (refused before any option runs). So no other arm moves.

6. The four places:
- docs/configuration.md:244: YES. The page speaks of built-in gates (its example is `check compile`), and "It does not promote a run whose tool emitted no trailer at all" is now untrue of one. test.md takes the same exception. Add this as the last sentence of the paragraph: "One gate asks for more: the built-in `check critic` with arguments requires a count, so a run of it with no trailer is promoted." No arm asserts its words: I6e77787 reads 240 and 242.
- lib/config.reference.yaml:501-505: NO. It comments an option with a `run:` of the project's own, and "this grammar" there is mix. A `run:` of a project's own is never asked for a count (case G).
- intent/llm/ARCHITECTURE-shell.md:138: NO. It says what run_gate does to a counted run, and that stays true.
- usage-rules.md:61: NO. It speaks of a zero-count run, and that stays true.

7. Your premise that no run of today is one: I read it as true. At 3.6.1, with the real runner, over lib/critic and README.md: `--files`, `--staged`, `--severity-min` alone and no argument each end in one of the two lines at exit 0. Colour forced on and a locale other than C leave the line as it is. A caller's `--format` is refused by the census call (exit 2, "cannot be used multiple times"), and `--daemon` and a missing file are refused at 2. critics.md ("Headless runner") declares the same. A run with one language counted and another unread stays green (case D, `examined` 3), and no words claim otherwise.

8. The note's words: one entry, with these changes to yours. "a run that asked no rule" becomes "a run that asked no rule of any file". "`--staged` typed out with nothing staged is such a run" follows two kinds of run now, so it becomes "`--staged` typed out with nothing staged asks no rule of any file". "`grammar: generic` on the option" becomes "beside that `run:`", since the key without a `run:` is read by nothing (case J). The whole entry:

**`check critic` with arguments of its own fails, and says that no file was counted as examined, when no rule was asked of any file, or when devbin finds no count in the runner's output (issues `Id7344cf` and `I11ab868`).** `--staged` typed out with nothing staged asks no rule of any file. With Intent 3.2.1 or later, a run that asked no rule of any file sealed green with no count, because devbin's counter did not read the line that the runner prints for it. Intent 3.6.1 gives a count in each run at exit 0. `--allow-empty` passes each kind. With no arguments, over staged files, a run that asked nothing passes as before. It now says `no tests ran (--allow-empty)` again, and its seal gives `examined` 0. A run with no arguments in whose output devbin finds no count passes as before too. A project that gives the `critic` option a `run:` of its own keeps the `critic` grammar, so a run of it that asked nothing fails too, as with nothing staged. `grammar: generic` beside that `run:` stops the count. A run of it in whose output devbin finds no count passes as before.

Say if you change a word of 8. I write it into rn-next/words.md after vc lands the unit.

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
