devbin test bats [paths...] [bats flags...]
devbin test scans
devbin test --failed
devbin test --weights <system>=<log>...
devbin test purge [--prior-to <date>] [--dry-run]
devbin test all

Run the Devbin suite: BATS unit files under `tests/unit/`, one file per concern.
`bats` runs it, whole or targeted; `scans` runs its tree scans alone.

  bin/devbin test bats            the whole suite
  bin/devbin test bats tests/unit/help.bats
  bin/devbin test all             the same thing, via the synthesised `all`
  bin/devbin test scans           only the tree scans, the tests tagged `treescan`
  bin/devbin test --failed        only the tests the last run failed

## The whole suite runs in two lanes

Handed nothing for bats, `test bats` and `test all` run the whole suite in two
lanes when GNU parallel is installed:

  1. every test not tagged `serial`, N at a time, under `bats --jobs N`;
  2. then the tests tagged `serial`, one at a time.

The run's first line names N and the GNU parallel it found. N is half the CPUs and never fewer than twenty-four: a lane's tests spend most of their time waiting, so a machine runs more of them at once than it has CPUs, and only one with more than forty-eight CPUs runs half of them. `DEVBIN_TEST_JOBS` sets it, to a whole number or to `all`, one test per CPU the machine has:

  DEVBIN_TEST_JOBS=4 bin/devbin test all
  DEVBIN_TEST_JOBS=all bin/devbin test all

devbin's own workflow sets `all` on every job that runs the suite. A machine whose CPUs neither nproc nor getconf can count refuses `all`, rather than guessing a number.

Where `DEVBIN_TEST_JOBS` is unset, `DEVBIN_JOBS` sets N: a shared desk's one cap for every tool a run starts, which a declared command inherits too, to bound its own tools. `DEVBIN_TEST_JOBS` still wins where both are set, and the first line names whichever it read.

The two lanes write one seal and give one verdict. The run fails when either
lane fails, and when the lanes did not run every test `bats --count` counts,
each exactly once; its last line says how many ran in each.

Before that line the run names each file of the parallel lane with its wall time, the slowest first, a wait for a free job slot included, then the serial lane's time and the load average at the run's start and end. A file that failed is named with its exit.

`DEVBIN_TEST_FILE_SECS` sets a time limit, in seconds, on each file of the parallel lane. A file that runs that long is ended there: the run prints the file and every process it started, names the file among the times, and fails. Where it is unset, no file has a limit. One lane has no limit, and its first line says so. devbin's own workflow sets it on its WSL job alone.

bats holds each file's results until every earlier file has printed, so the output can sit still while most of the suite has finished. Whenever it has been quiet for a while, the run says on stderr how many of the parallel lane's files and tests are done, with a terminal or without one. The run's log never holds that line.

Without GNU parallel, or with `DEVBIN_TEST_JOBS=1`, the suite runs in one lane,
one test at a time, and the first line says why. A run handed paths or bats
flags is a targeted run: bats gets exactly what it was handed, in one lane, and
its own `--jobs` works there.

A test belongs in the serial lane when contention can eat its wall-clock
margins. Tag it on the line before it, and say why:

    # Waits out a 0.25 s heartbeat, which a loaded machine can delay.
    # bats test_tags=serial
    @test "a fractional interval beats ..." {

## The tree scans alone

`test scans` runs every test tagged `treescan`: the tests whose verdict is over a set of this tree's own files found by walking it, so a change anywhere can turn one red. A fix runs its own tests and then `test scans` before it lands; the cut runs everything. `test all` does not run it, since it runs every tagged test in place. `bin/devbin help test scans` says what counts as a scan and how to tag one.

## Rerunning what failed

`test --failed` reruns only the tests the last bats run failed, as `mix test --failed` does. It reads the newest seal under `tmp/test/`, takes each failed test's name and file from it, and runs bats on those files with a `--filter` matching those names exactly. That run seals like any other, so the next `--failed` reruns what is still failing, and once it is green it says so and runs nothing. Then run the whole suite once more: `test all`.

## The shards' weights

`test --weights` rewrites `tests/unit/.lanes-weights`, which CI's shards deal the suite's files out by, from one run's shard logs. It runs no test. `docs/releasing.md` ("What CI covers, and when") says when to run it and which logs to give it.

## Removing old runs

`test purge` removes old runs from `tmp/test/`, and `test purge --dry-run` names each file it would remove. This handler hands the word to devbin's shipped verb, so it works here as in any project: `lib/pages/test.md` ("purge") gives what each gate keeps and what `--prior-to` takes.

## The verdict is a file

`test bats` is a sealed gate: it writes `tmp/test/<stamp>.bats.out` and its `.errors` companion, and prints its seal line. `lib/pages/test.md` says what the pair and the line hold, and how a run that examined nothing fails.

## Writing tests

Every test runs in its own temp directory outside the checkout, and teardown
refuses to remove anything that is not one. Load the shared helper first:

    load "../lib/test_helper"

The rules a test here keeps are in `usage-rules.md`'s Tests section.

## See also

  bin/devbin help check           the read-only gates
  bin/devbin check all            what CI runs, and what a commit should pass
