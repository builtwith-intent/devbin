---
issue: Ifd82a4d
title: fmt md leaves a given file that prettier ignores as it was, and its seal reads green
status: CLOSED
severity: medium
created: 2026-12-17
closed: 2026-12-18
reporter: Matthew Sinclair
---

`bin/devbin fmt md <path>...` gives each path to `npx --yes prettier --write`. Prettier 3 reads the `.gitignore` and the `.prettierignore` in the folder that it runs in, which for fmt md is the project root. It skips each file that they name, prints nothing for it, and exits 0. fmt md reads nothing of what prettier skipped. So the file stays as it was. fmt md exits 0, and its FMTMD seal reads green. This is a silent failure (IN-AG-NO-SILENT-001). The Desk reported it on 2026-12-17 from another project's copy of the same call. dc measured devbin's own arm the same day. builtin_fmt_md in lib/cmd/fmt is the only prettier call in lib/ and bin/. check format has no md arm, by design.

## The measure

dc's probe kit `fmtmd` ran in one light Desk slot on 2026-12-17, from 18:31:51Z to 18:32:09Z by date -u. It vendored devbin from canon at 9b17730fa2c5 into a new git repository. lib/cmd/fmt has the same blob there as at v0.1.42 (61268e3eb9b5). The versions were node v26.15.0, npx 12.2.3 and prettier 3.10.3. Each fixture held the line `* one`, which prettier writes as `- one`. The probe's .gitignore named `ign/`, `igndir/`, `igndir2/`, `skip.md` and `tmp/`. Its .prettierignore named `pign/`. Each command ran with its cwd at the probe's root. The kit's runs/ folder holds each case's command line and its whole output.

- c1, `bin/devbin fmt md one.md`: one.md changed. Prettier printed `one.md 14ms`. rc 0, seal green.
- c2, `bin/devbin fmt md ign/one.md`: the file stayed `* one`. Prettier printed nothing. rc 0, seal green.
- c2t, `bin/devbin fmt md tmp/note.md`: the same as c2.
- c3, `bin/devbin fmt md pign/one.md`: the same as c2. Here the .prettierignore names the folder.
- c4, `bin/devbin fmt md two.md ign/two.md`: two.md changed, and prettier printed `two.md 8ms`. ign/two.md stayed `* one`, and prettier did not name it. rc 0, seal green.
- c5, `npx --yes prettier --file-info <path>`: for one.md, `{ "ignored": false, "inferredParser": "markdown" }`. For ign/one.md, tmp/note.md and pign/one.md, `{ "ignored": true, "inferredParser": null }`. rc 0 for each.
- c6, `npx --yes prettier --write four.md`, then `npx --yes prettier --write ign/three.md`: four.md changed, and prettier printed `four.md 9ms`. ign/three.md stayed `* one`, and prettier printed nothing. rc 0 for each.
- c7, `bin/devbin fmt md` with no path: the arm gave prettier `./four.md ./one.md ./skip.md ./three.md ./two.md`. Prettier printed `four.md 9ms (unchanged)`, `one.md 1ms (unchanged)`, `three.md 1ms` and `two.md 0ms (unchanged)`, with no `./` before a name. It skipped skip.md and printed nothing for it. rc 0, seal green.
- c8, nested/x.md under a `nested/.gitignore` that holds `*`: `git check-ignore -v` names it as ignored. `--file-info` reads `"ignored": false`. fmt md changed it. rc 0, seal green. Prettier 3 reads only the .gitignore in the folder that it runs in.
- c9, `bin/devbin fmt md igndir` and `bin/devbin fmt md igndir2/`: igndir/a.md and igndir2/a.md stayed `* one`. Prettier printed nothing. rc 0, seal green. `--file-info igndir` and `--file-info igndir2/` each read `{ "ignored": false, "inferredParser": null }`.
- c10, `npx --yes prettier --file-info one.md two.md`: rc 1, with `[error] Cannot use --file-info with multiple files`.
- c11, a second probe whose own node_modules holds prettier 2.8.8, and whose .gitignore names `ign/`: `--file-info ign/one.md` reads `"ignored": false`. `bin/devbin fmt md ign/one.md` changed the file, and prettier printed `ign/one.md 14ms`. rc 0, seal green. Prettier 2 reads no .gitignore, and npx runs a project's own prettier.

The driver's verdict was 11 cases ok and 1 NOT. The NOT, in c6's second write, is a fault of the probe. npx 12 prints `npm notice run 'prettier' --write ign/three.md` before the run, and the probe's check for the file's name matched that line. Prettier itself printed nothing for the file. The same notice took the place of prettier 2's version on the summary's c11 line. The version 2.8.8 is read from the second probe's node_modules/prettier/package.json. The driver merged stdout and stderr, so it did not measure which stream carries npm's notice.

## The want

fmt md refuses, by name, each file that it was given, directly or in a folder, which prettier did not process. The run then exits non-zero, and its seal reads red. `prettier --write` names each file that it processes, changed or not (c7). The builder chooses how to do it. One way is to compare prettier's own list of the files that it processed with the files that fmt md gave it. A `--file-info` check of each argument is not enough: it reads `"ignored": false` for a folder that prettier skips whole (c9), and it takes one npx call for each path (c10).

## Questions for the builder

1. A folder. A folder argument that prettier skips whole (c9) is refused. A file that prettier skips inside a given folder can be correct, as in the no-path sweep (c7). Which skipped files in a given folder does fmt md refuse?
2. When to refuse. cc's reading, as the seat for the core, is that a refused run formats nothing. A check after prettier's run, from its list, finds a skipped file only after prettier has written the other files. A check before the run needs one npx call for each file (c10), and it must also answer question 1.

Not measured: a prettier flag such as `--log-level` changes what prettier prints, and fmt md passes such a flag on to prettier.

## Readers and pages

- tests/unit/buildfmt.bats, the arms "fmt md formats root Markdown only, and says why" and "fmt md formats explicit paths when given them". Both use fakebin's default npx (tests/lib/test_helper.bash), which prints `ran:npx args=<words>` and exits 0 for every call. The fix changes that fake so that it answers as prettier does, and it says what fmt md does with an answer that it cannot read.
- A new arm goes red on the arm as it is now: a given file that the .gitignore names is refused by name, and its seal reads red.
- lib/pages/fmt.md says that the arguments after `md` go to prettier, so they can carry prettier's flags. The fix tells a flag from a path, and the page gets one sentence for the refusal. lib/pages/check.md and docs/authoring-commands.md say only that fmt md skips a missing formatter, so the fix does not change them.

Size S. The fix goes into the next release, and vc sets who builds it then.

Resolution: Landed on main as 2683285d28d3, from cc's tip 72d1f25ee43c, on 2026-12-18, on hv's word to build the open fixes with no release (vc decision 518). fmt md now reads the list of files that prettier prints after it runs, and fails, naming the path, when prettier did not process a path that it was given. The Desk slot 01MA436HG6D8T8XXV1V8KFX2TB ran buildfmt.bats whole (50 arms), the help arm that reads each built-in's shipped page, every treescan arm (169) and lint, all green. The answers to the issue's two questions, on vc's word: (1) fmt md refuses a given file that prettier did not process, and a given folder in which prettier processed no file. A file that prettier skips in a given folder where it processed other files does not fail the run: it is the project's own ignore, as in the bare sweep. (2) A refused run keeps what prettier formatted. The check runs after prettier's run, from prettier's own list, and the run exits non-zero with a red seal. The reason: this keeps one rule in lib/cmd/fmt, fmt swift's rule of issue 0139, "A PARTIAL LIST FAILS fmt, AND WHAT IT LISTED IS FORMATTED". Measured: prettier 2.8.8 printed `ign/one.md 23ms` for a file that it did not change, with no suffix. With FORCE_COLOR=1, cat -v showed its bytes as `^[[90mign/one.md^[[39m 24ms`. prettier 3.10.3 with FORCE_COLOR=1 printed `^[[90mmy notes.md^[[39m 14ms (unchanged)` for a file that it did not change, and `x.md 1ms` for a file that it changed. The read strips the colour codes, and takes the path as the text before the last " <n>ms".

Added after the close: Ifd82a4d-2, 03423addc8e6, on hv's two words after a try of the build (vc decisions 521 and 522, option A). Where a line names a path that prettier did not process, that line is the run's message, and fmt md prints no closing line. The closing line, "prettier listed no file that it processed", now prints only when no line named a path, as for a pattern that prettier expanded to no file. The run still fails in each case.

---

_Generated by Intent v3 from the issue canon. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
