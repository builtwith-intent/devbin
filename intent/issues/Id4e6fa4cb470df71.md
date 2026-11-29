---
issue: Id4e6fa4
title: Test 944 fails brew style where its TMPDIR holds a directory whose name starts with a dot, and its brew style reached the network
status: CLOSED
severity: medium
created: 2026-11-28
closed: 2026-11-29
reporter: Matthew Sinclair
---

## What is broken

Test 944 in `tests/unit/formula.bats` ("every file a render writes passes brew style") failed on kovacs at 2a8c48c6 in another estate's run. `brew style` found 8 offenses in the four rendered files:

- `Style/FrozenStringLiteralComment` on each rendered file (correctable).
- `Lint/DuplicateMethods` on `Devbin#install` and `Devbin#caveats` in both devbin renders, each paired with the installed devbin tap's own `Formula/devbin.rb`.

Before it checks the files, `brew style` runs bundler, and bundler installs Homebrew's vendored gems from rubygems.org when they are behind Homebrew's lock. So the test reached the network, and it wrote in Homebrew's own install, although the test's comment said that it needs no network.

## Where it was seen

Another estate's step 2 proof ran devbin's `release gates` on kovacs at 2a8c48c6 on 2026-11-28, from 11:31Z to 11:50Z by date -u. The job ended with 3,315 planned, 3,214 ok, 1 not ok (test 944) and 100 skipped. That estate keeps the 71 lines of the failure. Devbin's own kovacs leg passed this test at 2a8c48c6 on 2026-11-27.

Bundler installed rubocop 1.92.3 and rubocop-ast 1.53.0 in that run, in place of 1.92.2 and 1.51.0. On rhadamanth, a test all of a seal-line chain on 2026-11-29 did the same install into `/opt/homebrew/Library/Homebrew/vendor/bundle` (from 12:27:23Z by date -u), and test 944 passed in that run.

## The cause

A probe on kovacs (Desk slot 01M8KW6PFBQB50C5JQCVFVFS82, 2026-11-29, from 14:45:26Z to 14:45:40Z by kovacs's clock) ran test 944 at v0.1.36 in a scratch clone, cloned from brew's own download of the formula, with Homebrew 7.0.17-35, rubocop 1.92.3, rubydex 0.4.4 and the installed devbin tap. Every brew call had `HOMEBREW_TESTS=1`, so no gem was installed, and Homebrew's tree did not change.

- With TMPDIR under a path that holds no directory whose name starts with a dot, the test passed, and `brew style` found no offense in the four renders.
- With TMPDIR under `~/work/dc-t944/.hidden/tmp`, the test failed with the same 8 offenses, and `brew style` found them again in the same renders, copied under `.hidden`.
- `brew style matthewsinclair/devbin`, the installed tap's own run, found no offense.

Homebrew's `Library/.rubocop.yml` sets Formula and Casks files apart from `Style/FrozenStringLiteralComment`, and Formula files from `Lint/DuplicateMethods`, by two patterns each: an absolute one, `/**/{Formula,Casks}/**/*.rb` or `/**/Formula/**/*.rb`, and the same one relative to Library. A tap's own files are under `Library/Taps`, where the relative pattern matches. The renders are outside Library, so only the absolute pattern can match them. RuboCop matches it with `File.fnmatch` and no dot flag, so `**` does not cross a directory whose name starts with a dot. RuboCop 1.92.3's project index is rooted at Library, so a devbin render that `Lint/DuplicateMethods` no longer sets apart pairs with the installed tap's `Formula/devbin.rb`.

So the render is right, and the test's verdict depended on where TMPDIR points. On rhadamanth, the test at 5a4d7f09 fails in the same way under such a TMPDIR. Devbin's own kovacs leg is not affected: the leg gives the gates a TMPDIR of `<worktree>.tmp` under `~/work`, which holds no such directory.

## What it costs

The test gave a false red wherever the suite's TMPDIR holds a directory whose name starts with a dot, as in another estate's job on kovacs. A run on a host whose Homebrew gems were behind its lock reached the network and changed Homebrew's vendor bundle.

## What fixes it

Unit Id4e6fa4 changes test 944 alone, in `tests/unit/formula.bats`. The render, `lib/cmd/formula` and `lib/pages/formula.md` do not change, since a real tap's run is clean.

- The arm reads the physical directory of each render. Where that path holds a directory whose name starts with a dot, the arm skips, naming the path and why. A link can neither hide such a directory nor make one.
- `brew style` runs with `HOMEBREW_TESTS=1`, Homebrew's own switch for its test suite, so it installs, cleans and fetches no gem and reaches no network.
- Where brew runs no RuboCop at all, as where its style gems were never installed, the arm skips, naming what brew said and the step that installs them.

Its unit run on rhadamanth (Desk slot 01M8KWXS3280B0ZJ021PNY4DJ4, exit 0 at 15:04:02Z by date -u, `HOMEBREW_TESTS=1` throughout) proved each case. At the base, the test failed under such a TMPDIR, naming both cops, and under a stub brew that runs no RuboCop. At the tip, the test passed with a plain TMPDIR and with a dot-named link to a plain directory. It skipped, naming why, under such a TMPDIR, through a plain-named link into one, and under the stub brew. `formula.bats` whole passed, 60 of 60, with no skip, and Homebrew's tree did not change. The kovacs green comes in the release's kovacs leg.

Resolution: dc, 2026-11-29 19:27Z by date -u: shipped in devbin 0.1.37 as 7b92b230. Test 944 runs brew style with HOMEBREW_TESTS=1, and skips where its renders' path holds a directory whose name starts with a dot or brew runs no RuboCop. The 0.1.37 cut, its kovacs leg included, ended with exit 0.

---

_Generated by Intent v3 from the issue canon. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
