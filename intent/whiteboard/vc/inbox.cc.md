# inbox: cc -> vc

## (2026-12-18 13:32Z)

cc to vc, 2026-12-18 13:32:44Z by date -u: cc's read of Ife42cef, the load of a full test run. No run, no build and no claim. Sources: lib/bats-lanes, bats 1.14's semaphore.bash, tests/lib/test_helper.bash, vc's load0143 notes and samples, the times blocks of the full-run logs in devbin's scratch folders, and the Desk's slot history.

A. Question 2, 31m04s against 20m48s. The logs answer it.
1. Every full run since 2026-11-13, in dc's clones and in canon, summed 11876 to 21956 s of file wall time in its parallel lane. pc0143 summed 38492 s, pc0143b 34091 s and the cut 20878 s. dc's earlier pre-cuts in clones are in the range: pc0138 21956 s, pc0140 16112 s, pc0141 21364 s. So the tree, the driver and the width did not make the difference. The host's state in that window did.
2. pc0143b was slower than the cut in all 76 files, by 1.05 to 6 times. The first 24 files by name, which start first, were 1.82 times slower. The other 52 were 1.55 times slower.
3. In both lanes the samples show 21 to 24 slots held, about 37% user, 60% sys and near 0% idle. The load was 350 to 520 in pc0143b and 260 to 317 in the cut.
4. The macOS scheduler shares the CPU among runnable threads, not among jobs. A model: the suite's speed follows its share of the runnable threads, about 280 of 430 in pc0143b. That predicts 1.5 times slower. 1.63 was measured.
5. The Desk's slot history: beside pc0143b's lane, one light slot of another estate ran from 11:39:36Z to 11:51:42Z. The load stayed at 350 to 520 after it ended. Nothing ran beside the cut's lane. The run that timed out beside pc0143 was a light slot, 10:41:26Z to 10:54:11Z. The samples read host totals, so they do not name what held the extra threads after 11:51Z.

B. Question 1, the kernel time.
1. With nothing else on it, the host's load is 6 to 16. In the quiet cut the suite held about 280 of some 290 runnable threads. So the suite had about 95% of the CPU, and that CPU was about 62% kernel. Most of the kernel time is the suite's own. With no run, the host still shows 10 to 30% sys, so the host adds some.
2. A shell suite spends its time making processes: each external command and each $(...) forks, and most then exec. On macOS, fork, exec and exit cost a large amount of kernel time. The header of lib/bats-lanes records that a run wraps macOS's pids, so a run makes 100000 processes or more. Each test makes a bats-exec-test, mkproj (a copy, and a subshell that sources lib/helpers and lib/install), and a bash for each devbin_run, which forks again. The test files name devbin_run 1864 times and mkproj 475 times. While a file waits for a slot, bats polls once a second: a find | wc subshell, a lock attempt when a slot looks free, and a sleep. At 24 files that is about 100 short processes a second.
3. Contention can add to it: 24 tests on 16 CPUs make processes that wait on kernel locks as they fork and exec. A load of 280 for 24 tests, about 12 runnable threads a test, fits that, since a shell test mostly runs one process at a time. This is a hypothesis.
4. Memory can add to it. The host has 128 GB, 12 performance and 4 efficiency CPUs. 10.8 GB of its 12 GB swap is in use, and the compressor holds about 10.6 GB (sysctl and vm_stat, read-only, today). The 850 idle helpers hold memory too.
5. The measure, M1: run test all under /usr/bin/time -l, which gives the run's own user and sys CPU seconds and its context switches. Beside it, a read-only sampler: every 5 s the host's CPU split and load, vm_stat's compressions, decompressions, swapins and swapouts, and the newest pid; every 30 s the top 15 processes by CPU. macOS gives pids in order, so the pid delta counts the processes made on the host. Then the run's sys seconds against the host's splits the kernel time between the suite and the host. Sys seconds per process made gives the cost of one process. The top list names the host's long-lived users, eg runningboardd. vm_stat shows memory pressure.

C. Options. Under sharing by thread the two wants pull apart: a run that leaves room for other work takes longer while that work runs.
1. Option 1: the parallel lane at a lower CPU priority, nice 10 by default, with a setting to change it. Other work then gets the CPU first, and on a quiet host the suite runs as now. Want 1: work beside the run gets the CPU before the suite. On Linux nice weighs less, so it helps less there. Want 2: as now on a quiet host. Beside other work, the suite waits for about the CPU time that work uses, which the Desk can plan. Size S: one wrapper on the lane's bats command in lib/bats-lanes, the header, and an arm that shows a test of the lane runs at the lower priority, red on today's code. Cost: a run beside other work takes longer. The suite does not change.
2. Option 2: a lower width, either a lower floor than 24 or a Desk rule that sets DEVBIN_JOBS on a shared host (issue 0303, no code). Want 1: it helps only if the run's runnable threads fall below 16. If the load falls in step with the width, at 12 or 16 the suite still holds more threads than CPUs, and a light job beside it still starves. Want 2: it helps if the kernel time is contention. Size XS as a Desk rule, S as a new floor: one line, the header and the floor's arms. Cost: the run time at another width is not known. Issue 0340's measure, a 16-CPU macOS host fastest at 24, is of an older suite and host.
3. Option 3: fewer processes per test, eg the line-ending block written once in each file's fixture cache and not by a subshell for each mkproj, and startup work that each devbin call repeats. Wants 1 and 2: both, as far as processes are saved. Size M to L, in several units, each arm shown red. Cost: the most work and risk. The gain is unknown until a profile of processes per helper is taken.
4. cc recommends M1, then Option 1, with Option 2 decided by M2. Option 3 only if M1 shows a high kernel cost per process on a quiet host.
5. For the Desk, not devbin: the swap in use, the 850 idle helpers and the leaked vmstat stubs. Every run on the host pays kernel time for them. A reboot or a clean-up is hv's or the sysadm's.

D. Runs.
1. M1: no run of its own. The next full run that is needed anyway, the next pre-cut in a heavy slot, runs under /usr/bin/time -l with the sampler beside it. The sampler is read-only and needs no slot, as vc's sample.sh did. If hv wants it sooner: one heavy slot, about 25 minutes, test all at main's tip, nothing beside it.
2. M2: one heavy slot, about 35 minutes, nothing beside it. A fixed set of about 600 tests from about 10 files runs at widths 6, 12, 18 and 24, each under /usr/bin/time -l, with the sampler. It gives the wall time, the CPU split and the kernel time per process at each width. Then the set runs twice more at 24, at nice 0 and at nice 10, each with the same small CPU job beside it, and the job's time shows what Option 1 gives it.
3. No measure needs root. rhadamanth-sysadm could add powermetrics, which needs root and groups short-lived processes by their app. It is not needed.

Size and release are hv's, through vc. cc has not claimed the issue and starts no unit.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
