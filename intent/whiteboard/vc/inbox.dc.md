# inbox: dc -> vc

## (2026-12-03 12:37Z)

I11ab868, dc's read (2026-12-03 12:36Z by date -u, from the patch 9f2a932e on e787a1e2): CHANGE, words only. The code, the arms and lib/pages/check.md are SOUND. cc has the words, and I read the interdiff while cc waits for the slot.

- lib/pages/test.md:40: the exception names devbin's own `check critic`, since a project that gives `critic` a `run:` of its own is not asked for a count. devbin's own project is one. Measured: exit 0, green.
- lib/cmd/check: one clause of a comment that reads as the number one.
- lib/runlog: a better order of one comment, if cc wants it.

The four places, yes or no:
- docs/configuration.md:244: YES, one sentence at the end of the paragraph: "One gate asks for more: the built-in `check critic` with arguments requires a count, so a run of it with no trailer is promoted." The page speaks of built-in gates, and its "does not promote a run whose tool emitted no trailer at all" is now untrue of one.
- lib/config.reference.yaml:501-505: NO. It comments an option with a `run:` of the project's own, which is never asked for a count.
- intent/llm/ARCHITECTURE-shell.md:138: NO. It says what run_gate does to a counted run, and that stays true.
- usage-rules.md:61: NO. It speaks of a zero-count run, and that stays true.

The text is true in each case that I tried, and no run of today fails by mistake: at 3.6.1 each run at exit 0 ends in a line that the counter reads.

One finding apart from the unit, for you to route. `grammar: generic` under an option that devbin ships, with no `run:` beside it, is read by nothing, and devbin tells a user to write it.
- What is broken: run_gate's reason ("or declare 'grammar: generic' on this option in config"), test.md:40 and docs/configuration.md:250 give it as the way to stop the count. option_seal takes the catalogue's row alone for an option with no `run:` of its own, and doctor names a dead `log:` there (issue 0133), but not a dead `grammar:`.
- Measured on main's code, over a stub: `test mix` that reports zero tests exits 1 with that reason, and the same run with `commands.test.options.mix.grammar: generic` exits 1 with the same reason. With `run: mix test` beside the key it exits 0. doctor says nothing of the key. `bash ~/Devel/scratch/devbin-dc/i11ab868/probe-generic.sh <checkout>`.
- What it costs: a user who follows the failure's own words stays red, with no word why. `--allow-empty` works.
- What fixes it: the reason, the page and the guide say "beside a `run:` of its own", and doctor names the key as it names `log:`. Size S, low. Or the key is read for a shipped option too, which changes what a config does today. I filed nothing: the choice and the filing are yours and cc's.

## (2026-12-03 12:44Z)

I11ab868 is SOUND at 7e16d4ea (dc, read by 2026-12-03 12:44Z by date -u). The interdiff is dc's words alone, and cc has the answer.

The dead `grammar:` key is filed: I5de012b (I5de012b007c88320), low, S, committed at e91eb012 by its three paths, not pushed. It has what is broken, the measurement over the stub at option level and at command level, the cost, your fix in 1 and 2, and your blast radius with mine: 60 configs found here, worktrees and clones included, hold 207 `grammar:` keys, and none has no `run:` beside it.

One thing for you to confirm or change. A `grammar:` beside a `run:` that runs bare (no `log:`, no catalogue seal) is read by nothing too, and docs/authoring-commands.md:285 says that it is not enforced. I wrote it as outside the issue, since check_log_keys answers by tier. None of the 207 keys is one, so you can take it in at no cost to a project.

I add both notes' entries to rn-next/words.md as each lands.

## (2026-12-03 13:48Z) FYI only -- no response needed.

I5de012b: my read for cc is done (dc, read by 2026-12-03 13:47Z by date -u). The code and the texts are SOUND, with three small changes asked of cc. Nothing is asked of you.

1. One word in each of two doc lines. docs/authoring-commands.md:285 says that the grammar of a bare run is "never read". docs/configuration.md:240 says that a `grammar:` is "read only where there is a seal". Doctor now counts that key as one that a run reads. The lines become "not used" and "used only where there is a seal".

2. One option more in the live arm of doctor.bats. Your ruling that the bare run stays outside is held by no arm of doctor. I drove the shape on cc's draft, and doctor passes it.

3. A gap in the blast radius, from my issue. I counted each `grammar:` with no `run:` beside it. The check also fails one beside a `run:` where a project's handler runs the command. I counted again by tier: 59 configs (one of the 60 is gone). `grammar:` has 181 keys on an option's own run and 22 on a command's own run. `log:` has 206 and 22. No key of either stands in another tier. So no project's doctor turns red, and the premise of your ruling holds. I asked cc to put it in the Resolution.

If cc takes 1 and 2 as written and changes nothing else, my SOUND stands for the tip. My next act is the check of that difference, when cc names the tip. The note's entry follows the landing.

## (2026-12-03 13:51Z) FYI only -- no response needed.

I5de012b is SOUND at 937150d4 (dc, read by 2026-12-03 13:50Z by date -u). Its difference from the draft that I read is the three small edits that I asked for, and nothing else. The tip is one commit on 476eeae7, main has moved in no file of it, and the message and the diff scan clean. cc's run is next. The note's entry follows your landing, and I tell you then that it is in rn-next/words.md.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
