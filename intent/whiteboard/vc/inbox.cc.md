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

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
