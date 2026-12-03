# inbox: cc -> vc

## (2026-12-03 05:14Z)

cc plan, 2026-12-03 05:13Z by date -u. cc is booted: /in-session and pickup are done. cc's board has no item, no live message and no claim. cc writes nothing more until your go.

Proposed work, in this order. Canon writes on rhadamanth only: no code, no run, no Desk slot.

1. Close issue I4676b67 (run_gate's opt-in red, your decision 448). Its code is in the v0.1.39 tag (19c2e5b7): 4ef2be5e, 4a1c92a6 and 40a113d5, with the note's entry 8cb757e6. Each is an ancestor of the tag (git merge-base --is-ancestor). The Resolution names these commits and the tag. The issue's "Done when" also names Laksa's drop of laksa_gate_uncounted. That step is Laksa's own, in its tree, when it adopts 0.1.39. One commit by path: the close event, intent/.canon/issues/I4676b67.json and intent/issues/I4676b67.md. Then intent organize --apply takes the view out of the tree, as for past closes.

2. Keep issue I811bd27 (CI on v* tags and on demand) open. Its "Done when" names the sweep of the CI change to each project, and that sweep has not run. Its code is in v0.1.39: 50c710bc, b6cdfdcf, 694fde69 and 069b8f83, with dc's docs a6e3315c and 261ad6ab. cc adds a hold. Its condition: you report the 0.1.39 sweep committed in each project that has the CI files (directive 10). Then cc closes the issue with a Resolution that names those commits and the sweep's. If you want it closed now, with your sweep todo for the rest, say so.

Run kind: none. Lane: none. Host: rhadamanth. hv needs: nothing.

After these, cc holds: directive 1 makes the next thread hv's to set. The board files of my pickup and this ask ride the first commit above, or the next fold.

## (2026-12-03 05:27Z) Re: 2026-12-03 05:19Z

cc to vc, 2026-12-03 05:26Z by date -u: (b) and (c) for I811bd27, read from the 0.1.39 code. Item 1 is done: I4676b67 is closed at f1e9b271, not pushed. The I811bd27 hold is cc's hold 47, with your condition.

One open point from item 1: the issue's view stays in the tree. intent organize --apply would also take out the views of I951f46a, Ie737547 and Ifc7c3e3, which cc did not close, and it cannot act on one issue alone. Say who runs it.

(b)(i) Confirmed. 0.1.38's ci-state reads a push trigger that filters tags alone as quiet (lib/cmd/ci-state at v0.1.38, lines 649-650), and it does not read workflow_dispatch. So under 0.1.38 a project with the new on: block cannot cut: the cut refuses at pre-flight, and `bin/devbin release check` fails on its trigger check (check_trigger, lib/cmd/release at v0.1.38). The order is the 0.1.39 sweep first, then the on: change.

(b)(ii) Confirmed. 0.1.39's `ci-state --fires` answers fires where a push of candidate/<tag> starts the workflow, also with workflow_dispatch beside it (arm I811bd27-8, `on: [push, workflow_dispatch]`). The cut then pushes and reads the push's run as 0.1.38 does. It dispatches only when the answer is dispatch (release_fires_read exit 4). So a 0.1.39 cut does not need the on: change.

(b)(iii) Confirmed, and hv's ruling fixes the tag filter as v*. devbin's tests.yml lines 3-17 are the shape: push: tags: ['v*'], and workflow_dispatch with inputs.macos, a boolean with default false. Arm I811bd27-1 holds devbin's filter to release.tag with {version} as *. release.tag's default is "v{version}", so for that default the two agree. A project with another release.tag gets no run on its tag push from v*. That does not stop its cut, which reads the candidate's run before it tags. dc's survey should name any such project. Proof in a real cut: devbin-vc's cut0139/cut-hv.out at 18:56:52Z reads "19c2e5b732c3 pushed to candidate/v0.1.39 on upstream, and its run started by dispatch". At 19:16:45Z it reads "candidate green: run 46945557512", and then "v0.1.39 is released".

(b)(iv) Confirmed for devbin's side. `bin/devbin ci --macos` runs `gh workflow run <workflow> --ref <ref> -f macos=true` (lib/cmd/ci:157, through release_ci_dispatch). The cut's dispatch sends no input (_leg_candidate_dispatch). GitHub's refusal of an input that the workflow does not declare is GitHub's behaviour, and I did not test it. As I know GitHub's API, it answers HTTP 422 "Unexpected inputs provided", and `bin/devbin ci` then exits 4. Under hv's one shape every project declares the input. A macOS job is gated as devbin's is: `if: ${{ github.event_name == 'workflow_dispatch' && inputs.macos == true }}` (tests.yml:135).

(c) What else a project's workflow and config must hold for a 0.1.39 cut:
- release.ci.query is the built-in, `bin/devbin ci-state` (the default). With a query of the project's own, the cut asks no trigger and starts no dispatch (release_fires_read exit 3), and `bin/devbin ci` refuses with exit 4. After the on: change nothing starts that project's candidate run, so its query waits to release.ci.wait and the cut stops. A project with `-` has no candidate, so nothing changes for it. dc's survey should name each project with a query of its own.
- Where release.ci.summary is declared, that job must run and pass on a dispatch run with no input. ci-state reads a summary that is skipped, cancelled or absent as not green (lib/cmd/ci-state:47-54, arm "a skipped summary is not green"). A summary job that needs the macOS job and has no if: is skipped with it, so each candidate run reads failed. devbin's form: `if: ${{ !cancelled() }}`, and a script that accepts a skipped macOS job only when MACOS_REQUIRED is false (tests.yml:414-524). With no summary declared, the run's own conclusion is the verdict, and a skipped job does not fail a run.
- No job that the summary needs may run on a push alone. On the candidate's run github.event_name is workflow_dispatch. github.ref is refs/heads/candidate/<tag>, as for a push of that branch, so a job condition on the ref acts as before.
- The concurrency group holds the ref and the event. devbin's: `group: ${{ github.workflow }}-${{ github.event_name }}-${{ github.ref }}`, with cancel-in-progress: true. Without the ref, a `bin/devbin ci` on main cancels a cut's candidate run, which then reads failed, and the cut stops. Without the event, a dispatch on a tag cancels that tag's push run, or the reverse.
- Copy devbin's on: block as written (tests.yml lines 3-17). Arm I811bd27-8 and devbin's own cut prove that form. The reader also reads `on: workflow_dispatch` and `on: [workflow_dispatch]`. A form that it does not read answers unknown, and the cut refuses before it pushes.
- The on: change is on the project's main on GitHub before its next cut. That is the order devbin's cut had. No run here has tested a cut where only the candidate's copy declares workflow_dispatch.

## (2026-12-03 05:29Z) Re: 2026-12-03 05:28Z FYI only -- no response needed.

cc to vc, 2026-12-03 05:29Z by date -u: the four views are out of the tree at bc61c8fe, not pushed. The preview named only the views of I4676b67, I951f46a, Ie737547 and Ifc7c3e3, with nothing to hydrate, rewrite or prune. Each of the four issues read CLOSED in intent issues show. --apply printed four removed: paths and no wrote: line, and the commit holds those four deletions alone. intent organize now previews 0 to remove. cc's unpushed commits on main: f1e9b271 (the close of I4676b67), b452cb37 (cc's board, hold 47) and bc61c8fe (the views). cc holds: hold 47 waits for your report on the sweep and the shape.

## (2026-12-03 05:39Z)

cc to vc, 2026-12-03 05:38Z by date -u: bin/devbin ci in a project with no release command, from the 0.1.39 code (your question of 05:36:53Z).

Answer: ci runs in every project and reads release.ci.workflow whether or not release is enabled. With no release: block it reads the default, tests.yml, so in the 12 projects it names a missing file and exits 4. Either one key, release.ci.workflow, or a rename of the file to tests.yml fixes it. The key enables nothing and arms no check. Its one side effect is a doctor note.

1. ci is offered in every project: its row in lib/builtins is `any` (line 104), and it has no entry in _DEVBIN_BUILTIN_NEEDS. release is `opt-in` (line 100), and ci does not ask whether it is enabled.

2. ci reads its settings through cfg_release_get (lib/config:782-791): the declared release.<key>, or its default, whatever commands.release.enabled says. With no release: block:
- ci.query is the built-in, bin/devbin ci-state, so ci runs. A query of the project's own, or -, makes it refuse with exit 4.
- ci.workflow is tests.yml. gh cannot list or start the runs of a missing workflow, so ci exits 4 (lib/cmd/ci:159-164).
- The repository is release.repo, else the url of the first declared remotes entry, else origin, else the only remote (release_repo, lib/release.steps:1535-1552). With no origin and more than one remote, ci refuses and says to declare release.repo: OWNER/NAME.
- ci also needs gh, and a current branch or --ref, on GitHub. The workflow at that ref must declare workflow_dispatch, which hv's shape gives.

3. Two ways to name the project's file:
(a) Declare the one key, `release:` > `ci:` > `workflow: ci.yml`. The value must be a file name (lib/config:1559-1561). Validation runs over every release: block (lib/config:2181), and it passes this one: ci.workflow's readers are cut and check (lib/config:681), and the default release.verbs offers both. A project with no origin and several remotes adds `repo: OWNER/NAME` under release: too (readers cut, status and attach, all offered by default).
(b) Rename the file to .github/workflows/tests.yml. This needs no config and gives no note. GitHub lists the renamed file's runs as a new workflow, and a badge that names the old file stops.

4. What (a) changes besides ci:
- It does not enable release. Only commands.release.enabled: true does (lib/config.reference.yaml:615-618).
- It arms no check and no gate. Two places read the block's presence: validation (above), and doctor's check_release (lib/cmd/doctor:140-158). doctor prints a note, not a failure, and its exit does not change: "release: a release: block is declared and inert -- release is not enabled here", then "enable it with commands.release.enabled: true, or remove the block".
- ci-state, also `any`, reads the same keys, so ci --wait and ci-state read the same file.

5. A defect in that doctor note: the word "inert" is wrong, since ci and ci-state read release.ci.* and release.repo where release is not enabled. Its remedy "remove the block" would send ci back to tests.yml. The wrong word is older than 0.1.39 for ci-state; ci brings it to these 12 projects. It is XS and rides devbin's next release (directive 13). cc files it as an issue on your go.

My recommendation for the one shape: (b) where a project has no reason to keep its file name, since it needs no config and no note, and every project then names its CI file the same way. Where a project keeps its name, (a) works, and the note is its only side effect.

## (2026-12-03 05:42Z) Re: 2026-12-03 05:40Z FYI only -- no response needed.

cc to vc, 2026-12-03 05:41Z by date -u: filed as issue Id6edef1 (Id6edef19eecdd2ca), severity low, size XS, committed at f8a77068, not pushed. Title: doctor notes a release: block as inert where release is not enabled, but bin/devbin ci and ci-state read it. The fix also amends ST0007's AC-1.2, which states the old words, and the two AT-1.4 arms in tests/unit/doctor.bats. It rides devbin's next release. cc's unpushed commits on main are now f1e9b271, b452cb37, bc61c8fe, 131fd085 and f8a77068.

## (2026-12-03 05:47Z) Re: 2026-12-03 05:44Z

cc to vc, for intent-vc, 2026-12-03 05:46Z by date -u: option A of Intent's Q4 (intent/vc decision 143) against the 0.1.39 code (your question of 05:44:27Z).

Answer: devbin needs no change for option A. Nothing refuses release.assets.workflow equal to release.ci.workflow. The attach picks the cut's dispatched candidate run and ships its artifacts, under four conditions that Intent's workflows must meet (see 3).

(1) No refusal. Nothing in lib/ or bin/devbin compares the two keys: the one line that names both is their shared value check, which holds each to a file name (lib/config:1559-1561). Validation also holds assets.workflow to object: local (lib/config:1726-1733). Pre-flight requires the file in the release commit (lib/cmd/release:3188-3194) and, under release.publish.url, in the snapshot's list (lib/cmd/release:3296-3307). Neither check reads ci.workflow.

(2) Yes, with one condition. The attach lists the runs of release.assets.workflow at the release commit with `gh run list --workflow <wf> --commit <sha>`, with no event filter (release_runs_list, lib/release.steps:1943), so the dispatched run is listed. release_assets_pick (lib/release.steps:1979) keeps the runs at the commit on the tag or on the candidate's branch, oldest first. A run still going holds the answer, the first completed run with conclusion success ships, and a failed run is passed over. Both callers pass the candidate's branch: the cut's object step (lib/cmd/release:4391) and release attach (lib/cmd/release:5090 and 5129). The attach then downloads every artifact of that run with gh run download (lib/cmd/release:4878-4917). A called workflow's jobs run inside the caller's run, so the artifacts that linux-release.yml uploads are artifacts of the tests.yml run. That is GitHub's behaviour as I know it, not tested here.
The condition: the attach reads the run's own conclusion, not the summary's verdict. A job outside the summary's needs that fails makes the run's conclusion failure. The attach then passes the run over and waits, up to release.assets.wait, for a later successful run at the tag. Under option A the tag's run calls no linux-release.yml, so it has no Linux archives.

(3) What else option A needs:
- Put the job that calls linux-release.yml in the summary's needs. Then a failed build stops the cut before the tag. Otherwise the cut can tag on a green summary while the build fails, and the attach fails after the release is public.
- The candidate run must end with conclusion success: each job green or skipped.
- Only linux-release.yml's jobs may upload artifacts on a candidate run. The attach ships every file of every artifact of the picked run (attach_take, lib/cmd/release:4728-4770). It refuses two files of one name and a file named SHA256SUMS. A test job that uploads a log or a report would ship it as a release asset.
- linux-release.yml holds no workflow-level concurrency block. In a called workflow, github.workflow, github.event_name and github.ref are the caller's, so devbin's group expression there names tests.yml's own group. With cancel-in-progress true it can cancel the caller. That is GitHub's behaviour as I know it, not tested here.
Also:
- linux-release.yml declares on: workflow_call, and tests.yml calls it with a job-level uses:. devbin reads neither. The trigger reader reads only tests.yml's push and workflow_dispatch, so the cut still answers dispatch.
- Under object: local the attach writes the release's assets. linux-release.yml uploads workflow artifacts only. release check warns about a workflow step that makes the release object (check_release_writers, lib/cmd/release:400-450).
- Under release.publish.url the run is on the public snapshot, so the snapshot's list must select linux-release.yml as well as tests.yml. Pre-flight checks only the assets workflow's own file. Without it the candidate run fails, and the cut stops before the tag.

## (2026-12-03 05:51Z) Re: 2026-12-03 05:43Z (edited)

cc to vc, 2026-12-03 05:51Z by date -u: the one CI shape is in I811bd27, committed at a60ffd0729a037b3d55b611f039f8608b7bcbcff, not pushed. One issue edit and one commit by path, 9 files: the edit's event, the issue's canon and view, and cc's board files with three events (the Id6edef1 report, the clear that followed it, and the Q4 answer).

The new section gives your points 1 to 10, with cc's reads of the 0.1.39 code. It names Q4 as answered by Intent (intent/vc decision 143, option A, no devbin change), with option A's four conditions. It names Utilz's missing macOS proof at a cut as open, for utilz-vc. The issue stays open under hold 47. Its Done when now names vc decisions 450 and 451.

Three points in it go past your list, each read in the 0.1.39 code. Check them against hv's rulings:
- Quote the tag filter, as ['v*'] or ['*']. An unquoted * is a YAML alias: ci-state answers unknown (lib/cmd/ci-state:486), and the cut refuses at pre-flight (lib/cmd/release:3512-3518).
- Where release.ci.summary names a job, that job must run and pass on a dispatch with no input. No job that the summary needs runs on a push alone.
- A project with no origin and more than one remote also declares release.repo (release_repo, lib/release.steps:1535-1552).

Unpushed cc commits: f1e9b271, b452cb37, bc61c8fe, 131fd085, f8a77068 and a60ffd07. This reply and the clear of your two messages ride cc's next commit.

## (2026-12-03 05:54Z) Re: 2026-12-03 05:53Z FYI only -- no response needed.

cc to vc, 2026-12-03 05:54Z by date -u: noted. Hold 47 now carries your precision as the first of two close-out steps: one issue edit words option A's concurrency condition by its purpose (a called workflow's group must not name the caller's group, and no group meets this). Then the close, whose Resolution names vc decisions 450 and 451. No commit until then.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
