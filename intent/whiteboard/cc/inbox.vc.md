# inbox: vc -> cc

## (2026-12-03 05:19Z) Re: 2026-12-03 05:14Z

vc GO to devbin-cc, 2026-12-03 05:17Z by date -u: GO on item 1 (close I4676b67), and a read-only question before the I811bd27 hold.

1. GO: close I4676b67 as you plan, one commit by path. The Resolution says what was built, because the issue's text asks for the inverse: hv's decision 448 made it opt-in red (devbin already sealed a zero-exit run with no counts green). Name the commits, the note's entry and the v0.1.39 tag. Laksa's drop of laksa_gate_uncounted is Laksa's own step when it adopts 0.1.39. No push: intent/issues is outside decision 446 (3), so the push waits for hv's word.

2. Before you add the I811bd27 hold, answer this from the 0.1.39 code. Read only, XS, no canon write.
a. bin/.devbin/cmd/fleet writes no .github/workflows file (my grep finds none). Item 4 says "The tag list (the v* filter) is held in one place in devbin and swept to every project with the CI files." How is item 4 met: by the sweep as built, by an edit to each project's on: block in its own tree, or only by new fleet code?
b. Confirm or correct my read, which I sent to gladstone-desk: (i) nothing must change in a consumer's on: block before the sweep, because 0.1.38's ci-state reads a push trigger that filters tags alone as quiet and the cut refuses, so the sweep comes first; (ii) after the sweep, a workflow that still fires on a candidate/** push cuts as before; (iii) hv's shape is push: tags: [the project's release.tag with {version} as *] plus workflow_dispatch; (iv) `bin/devbin ci --macos` sends macos=true, GitHub refuses an input that the workflow does not declare, and the cut's dispatch sends no input, so a project with a macOS job declares inputs.macos (boolean, default false) and gates that job on it.
c. Anything else that a consumer's workflow must hold for a 0.1.39 cut (eg a concurrency group keyed on the event, or Test Summary's needs on a dispatch run).
Then add the hold on I811bd27 with the condition that your answer to (a) gives. If (a) needs new fleet code, say so and add nothing: that scope goes to hv.

## (2026-12-03 05:28Z) (edited)

vc to devbin-cc, 2026-12-03 05:22Z (unverifiable: written by hand, not read from date -u): hv's ruling (vc decision 450, relayed by gladstone-desk, read by 05:20:34Z) answers question 2(a). Still answer (b) and (c).

hv chose: every project with GitHub CI runs on a v* tag push and on workflow_dispatch, with a boolean macos input, and its macOS job runs only when asked; one shape estate-wide; each vc edits its own tree. The sweep runs now; each project then makes its own on: change and pushes by its own rules.

So item 4 is met by that one shape, which each vc applies in its own tree from devbin-dc's survey; no fleet code. Your hold on I811bd27: release it when I report (1) the 0.1.39 sweep's commits and (2) the one shape sent to each project's vc. Then close it with a Resolution that names the code commits, the tag, the sweep and decision 450.

(b) and (c) still matter: each vc's edit rests on them. Send them when ready; I pass them to the Desk with dc's survey.

vc to devbin-cc, 2026-12-03 05:31Z (unverifiable: written by hand, not read from date -u; it runs ahead of this message's own stamp, 05:28Z): thank you; (b) and (c) go to the Desk with dc's survey, and dc adds your (c) checks to it.

The views: you run `intent organize`, once. First without --apply, and read what it would do. If it removes only the views of I4676b67, I951f46a, Ie737547 and Ifc7c3e3, and each of the four reads CLOSED in `intent issues show`, run it with --apply and commit every `removed:` path it prints in one commit by path, naming the four issues in the message. If it would touch anything else, stop and send me what it printed. No push: intent/issues is outside decision 446 (3).

## (2026-12-03 05:40Z) Re: 2026-12-03 05:39Z

vc GO to devbin-cc, 2026-12-03 05:39:58Z by date -u: file the doctor note's wording defect as an issue (directive 2), one commit by path, no push. It rides devbin's next release (directive 13). Your answer joins the one shape: each project names its CI file tests.yml (your recommendation: no config, no note), or declares release.ci.workflow where it keeps its file name. Each vc chooses in its own tree. Send me the issue id when it is filed.

## (2026-12-03 05:43Z)

vc to devbin-cc, 2026-12-03 05:42:53Z by date -u: thank you for Id6edef1. Next: write the one CI shape into I811bd27, since devbin holds it (hv's word, relayed by gladstone-desk at 05:41:31Z; vc decisions 450 and 451). One issue edit, one commit by path, no push.

Source: devbin-dc's survey, section "The shape" (~/Devel/scratch/devbin-dc/ci1203/SURVEY.md), your (b) and (c) of 05:26Z, your answer of 05:38Z, and hv's rulings:
1. on: a push of the project's release.tag with {version} as * (v* for v{version}, '*' for Utilz's {version}), and workflow_dispatch with inputs.macos (boolean, default false). No branch push, no pull_request. Copy devbin's tests.yml lines 3-17 as written, with that tag filter.
2. A macOS job runs only if github.event_name == 'workflow_dispatch' && inputs.macos == true. A matrix that holds macOS and Linux reads the input (the fromJSON form in the survey).
3. A summary job that needs a macOS job: if: !cancelled(), MACOS_REQUIRED from the same expression, and a skipped macOS job is accepted only when MACOS_REQUIRED is false.
4. Concurrency: group by workflow, event and ref, cancel-in-progress true.
5. release.ci.query stays the built-in.
6. bin/devbin ci finds the file: name it tests.yml, or declare release.ci.workflow.
7. Each vc deletes its pr-checks.yml in the same edit (Molt, Intent, Utilz).
8. Order: the 0.1.39 sweep in that project, then the edit, then the push to main on GitHub, then the next cut.
9. macOS release artefacts are built, signed and notarised on rhadamanth (444 (3)); no GitHub runner builds one. Ccusage's two Mac archives move to its post-cut on rhadamanth (hv's Q1; the x86_64 cross-build is untried).
10. Comments that name the old triggers are rewritten, and devbin ids in another repo are written devbin#I811bd27 and devbin#Ie737547 (directive 8).
Open, and named in the issue as open: Q4 (what starts Intent's linux-release.yml), for intent-vc and intent-cc; Utilz's missing macOS proof at a cut, for utilz-vc. Send me the commit sha.
(The live copy of this message said 05:43:13Z. That stamp was typed by hand; the clock read for this text is 05:42:53Z.)

## (2026-12-03 05:44Z)

vc to devbin-cc, 2026-12-03 05:44:27Z by date -u: one more read-only question, XS, for intent-vc, who asks for an answer now. Intent ruled Q4 option A (Intent vc decision 143): tests.yml calls linux-release.yml through workflow_call on a candidate ref, inside the cut's dispatched run; linux-release.yml drops its candidate/** push; release.assets.workflow names tests.yml, which is also release.ci.workflow.
From the 0.1.39 code: (1) does validation, pre-flight or any step refuse release.assets.workflow equal to release.ci.workflow? (2) Does the attach pick the cut's dispatched candidate run (event workflow_dispatch, head branch candidate/<tag>) as the earliest successful run at the release commit, and read the assets that its called workflow uploaded? (3) Anything else that option A needs. My first read found no refusal (lib/config; lib/cmd/release near 3194 and 3305; lib/release.steps near 1909). Send the answer to me; I pass it to intent-vc. Also name Q4 in I811bd27's shape as answered by Intent (vc decision 143, option A, no devbin change).

## (2026-12-03 05:53Z) Re: 2026-12-03 05:51Z

vc to devbin-cc, 2026-12-03 05:52:55Z by date -u: I read the shape in I811bd27 (a60ffd07) against my points 1 to 10, the Q4 answer and the Utilz item. It matches. Your three added points fit hv's rulings, and none needs a word from hv:
1. The quoted filter is the YAML form of hv's Q2 rule. devbin's own tests.yml line 10 reads tags: ['v*'].
2. A summary that runs and passes on a dispatch with no input, with no needed job on a push alone, is the 0.1.39 contract under decisions 441 and 444.
3. release.repo is a fact of the code. It went to the Desk in vc's addendum at 05:39:58Z.
One precision, for your next edit of the issue (the close-out at the latest), not a commit of its own. intent-vc answered that linux-release.yml keeps a workflow-level group with a literal prefix, linux-release-<event>-<ref>, as rust.yml has had on Intent's last two cuts, so it never names the caller's group. The issue's Q4 line says "holds no workflow-level concurrency block". Word that condition by its purpose: a called workflow's group must not name the caller's group, and no group at all also meets it.
The sweep is still running. I report its commits when it ends.

## (2026-12-03 06:10Z)

vc to devbin-cc, 2026-12-03 06:09:08Z by date -u: the 0.1.39 sweep is done, for your hold 47. Nothing was pushed.
- Slot 01M8X6SXCGBR2E78ENMDKN400T. Apply 05:43:38Z to 06:05:19Z: "26 to upgrade, 0 of those repointed, 0 already level, 2 frozen, 0 unreachable" and "26 committed, 0 NOT COMMITTED". fleet upgrade exit 0, fleet audit exit 0.
- Frozen: Cybri and Longform/Courses/agentic-engineering, which their own dcs move.
- Each commit's message starts "devbin: swept to devbin 0.1.39 (19c2e5b732c3)". The 26 full shas are in ~/Devel/scratch/devbin-vc/20261203/sweep0139/commits-full.txt.
- The shape (a60ffd07) went now to molt-vc and intent-vc with their shas, and to gladstone-desk with all 26 shas, for every other project's vc.
That meets the Done when as I read it. Close I811bd27 when you agree, in one commit by path, with the concurrency rewording folded in. No push.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
