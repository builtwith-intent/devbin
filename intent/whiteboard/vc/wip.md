---
node: vc
name: Validation Claude
role: validation
session_id: dfa4c175-e7e5-44cc-836b-a7c0b0461ec7
heartbeat_at: 2026-12-02 07:53Z
status: active
focus: "2026-12-02 07:53Z by date -u: devbin-vc works devbin only; The Desk passed to gladstone-desk (control released 07:53:16Z). Next for devbin: 0.1.39 with I951f46a and the CI-on-tags change, cut only on hv's word."
claims: []
---

# Validation Claude (vc)

## DOING

_(none)_

## TODO

- Cybri keeps two local refs in devbin's canon, refs/keep/cybri/howto-run1 and howto-run2, for any run that repeats step 1 of its spike (cybri-vc, read by 2026-11-28 07:15Z by date -u: step 1's proof is on Cybri's main, and dc's scratch clone is not durable). Delete both when cybri-vc says the spike has ended. (edited)
- For gtools-vc at its next session (from molt-vc, Molt ST0cce65f/34e5, molt-dc's read of Claude Code's docs, 30 Nov): Gtools' estate text says to start a session in the content root or below it. A session started below the content root keeps the root's CLAUDE.md and its skills and agents up to the repository root, but loses the root's .claude/settings.json. Nothing asked of Gtools now.

## Holds

_(none)_

## Watch-outs

- Never run `fleet doc` while fleet lives in devbin: it writes a client's installs into a tracked doc. (edited)
- Watching a cut: fail on a "FAILED: " line, never the word "failed"; doctor's "N checks" line marks the gates done. (edited)
- `DEVBIN_FLEET_FROZEN` matches an estate's plan label; check for no "matches none" line before any --apply. (edited)
- Dev/opt/brew contract amendments go to molt-vc, utilz-vc, intent-vc and gtools-vc, agreed when all four answer. (edited)
- Two starts of one project's leg on one host are kept apart only by the Desk: lib/cmd/release and lib/release.legs hold no lock (dc and cc, 2026-11-26). Book every leg, and keep one heavy run on kovacs at a time. A lock is a unit of its own, on hv's word.

## Decisions

- hv's standing directives live on hv/wip.md; vc holds that pen under hv's grant. (edited)
- A peer's recommendation is never authorisation: measure it, then adopt, correct or refuse it. (edited)
- Never `git add -A` in the same command as a commit; scope a repair as narrowly as its check. (edited)
- `bin/devbin` is the invocation everywhere; `devbin_version` stays a hand-written literal. (edited)
- hv 2026-09-21: macOS and WSL CI run only on release tags, their candidates (decision 81) and on demand; superseded runs are cancelled. (edited)
- hv 2026-10-03: devbin keeps no list of its users; one licence text at LICENSE and lib/LICENSE.md, held byte-identical by test; every open item is an issue; ignore intent/docs/devbin-users.md. (edited)
- hv 2026-10-25: tmp/ stays a real directory; the no-vendor mode waited for devbin public, which it now is. (edited)
- hv 2026-10-25: critic legs carry no known-positive sample; a leg that asked nothing covers nothing. (edited)
- hv 2026-10-27: release candidates run CI's whole matrix; snapshot commits carry Matthew Sinclair <hello@matthewsinclair.com>; brew changes are proven from a local scratch tap. (edited)
- Landing rule (vc 2026-10-27): a unit, stack or chain lands as run by land-stack.sh when none of its files moved on main since its base; units sharing files run one after another. (edited)
- hv 2026-10-31: devbin may log into kovacs on its own, the remote-leg runner included, but always announces each login to kovacs-sysadm by message (what runs, where). (edited)
- AT rule (2026-10-31): a landing records green ATs for what it proved and red ATs naming the unit that turns each green, so a criterion reads satisfied only when whole; ids AT-<AC group>.<n>, the next free. (edited)
- hv 2026-11-05: nobody builds ccusage's ci-draft path; ccusage keeps its own finalize; dc's SPEC-cidraft.md stays if ever wanted. (edited)
- hv 2026-11-10: the estate desk is devbin-vc's ('I'm assigning The Desk to you'), re-taken on hv's word after each restart (latest 2026-11-13 15:01Z). (edited)
- hv's ruling, recorded 2026-11-23 11:31Z by date -u, relayed by intent-vc from Intent's hv decision 80 (2026-11-21, hv's words: "Crack on, tell me when it's ready to push, and you have the authority to push as needed.") and hv's first-hand word in intent-vc's session today ("yes, push everything to their remotes."): intent-vc pushes Intent's main itself, local then upstream, after a green build all at that HEAD. This replaces decision 76's push-by-devbin-vc; the Desk still books the build.
- hv 2026-11-24 17:16Z, live in devbin-vc's session, hv's choice of vc's option: for Intent, rhadamanth's local macOS leg is the macOS proof of a cut. intent-cc drops macOS from Intent's candidate CI (tests.yml test-macos, rust.yml's matrix); workflow_dispatch keeps macOS. Intent 3.5.3 is re-cut on that main. This changes decision 81's whole-matrix rule for Intent only.
- hv in devbin-vc's window, read by 2026-11-29 05:45Z by date -u, under devbin-vc's line '> devbin push': 'Sure do it. You have blanket approval to push intent/whiteboard commits on any project.' vc's reading: devbin-vc may push any commit that touches only a project's intent/whiteboard/ files and the canon events that the whiteboard verbs wrote with them. It pushes fast-forward, to the project's named remotes, after a clean scan of the commits' messages and diffs, with no further word of hv. A commit that touches any other path still needs hv's word. A project's own stricter rule stands until hv changes it, eg Gtools hv decision 73, which keeps each Gtools push to hv's word in gtools-vc's window. devbin-vc pushed devbin's 14 board commits to local and upstream at 05:46Z by date -u, after a clean scan: both remotes are at dfd027d43d4a.
- hv in devbin-vc's window, read by 2026-11-29 10:34Z by date -u, hv's words: 'btw i can only see rhad feom here so if gyges or kovacs need something then route it thru devbin-vc'. vc's reading: from where hv works now, hv sees only the windows on rhadamanth, so the route of vc decision 370 is back. Each matter on gyges or kovacs that needs hv goes to devbin-vc. devbin-vc puts it to hv in its own window, with its context, the question and the options, and relays hv's answer to the sysadm word for word, with its time. A sysadm waits for no answer in its own window. A Cybri matter still goes to cybri-vc, whose window is on rhadamanth. vc told gyges-sysadm, kovacs-sysadm and cybri-vc. kovacs-sysadm is back (10:35:06Z): policy 2cda3b16, cybrid active, 6 jobs, no cymgr unit, NTP synced, no change since fold 13; it holds until hv's go on Cybri's host bank.
- hv in devbin-vc's window, read by 2026-11-29 12:22Z by date -u, after devbin-vc's line that devbin's next release grows to L to XL, which ended 'unless you want this option moved to a later release': 'What I DO NOT WANT is multiple bullshit releases with the full build cycle. What I want is any code change that we need done all together and bundled into a single release cycle. AS I HAVE SAID ABOUT A BAGILLION TIMES.' vc's reading, with directive 13: devbin's next release is the one release cycle for every devbin code change that is open now. It carries the seal line, issues Id4e6fa4 and I18714e5, the XS fix of the seal ledger, Ccusage's gate option, and the six packages of ST7c3a851 (XL in all). This replaces the words of decision 407 that the six packages wait for a later release. devbin-vc asks each running estate's vc now for any other change that it needs from devbin, so that it goes in the same cycle. devbin-vc cuts once, after every change has landed. No plan offers a later release for open work.
- hv in devbin-vc's window, read by 2026-11-29 19:27Z by date -u, hv's words: 'can you also ask the non-pushed repos to also check in and conmit snd push at their next push'. vc's reading: in each project where the devbin 0.1.37 sweep committed and devbin-vc did not push (Cybri, Gtools, Intent, Molt, Utilz, Pipeliner and Arca/arca_catalog/ex), its vc commits its open work and, at its next push, pushes main with the sweep commit, by the project's own push rules, and tells devbin-vc. cybri-vc is told live. The vcs that do not run read it in part 4 of the estate plan at their next start. Cards has no remote, so hv decides whether it gets one.
- hv in devbin-vc's window, read by 2026-11-30 09:21Z by date -u, hv's words: 'ok, go with A on decision 16'. hv chose option A of vc's question under hv decision 16 (the line between cc and dc); the option text is vc's wording: cc builds each fix whole, including the callers in dc's files, and dc reads those changes before they land. It frees the 14 fixes that waited on it: dc's A04, A07, A10, C06, C08 and E01, cc's 6 lib/helpers issues, I70003ef (bin/devbin) and I6e77787 (lib/runlog). cc and dc act on it after fold 19's bounce.
- hv, read by 2026-11-30 16:34Z by date -u, in vc's window, hv's words: "devbin-vc has The Pen and The Desk. I will be remote, available via Herdr on iOS." The pen never reaches what hv keeps: pushes, cuts, deploys and kovacs or gyges acts still need hv's word.
- hv, read by 2026-11-30 18:03Z by date -u, in vc's window, hv's words: "ok that's great and _much_ more efficient. we should do that process from now on". Standing: the estate fold+compact cycle runs through Herdr. After each team's FOLDED, vc types /compact, presses Enter, waits, then sends /in-session in each of that team's Claude windows (~/Devel/scratch/devbin-vc/20261130/compact-cycle.zsh); never vc's own window, which hv compacts last.
- hv in devbin-vc's window, read by 2026-12-01 09:04Z by date -u, hv's words: 'A on the devbin cut, A on AE'. Devbin: option A of vc's question, in vc's wording: start the 0.1.38 cut now. devbin-dc writes the release note (released, dated), one pre-cut run on the Desk at the tip, then bin/devbin release v0.1.38 on rhadamanth, which pushes main and the tag and publishes the GitHub release and the formula. Canon is frozen from the cut's ask to its END. AE: option A, in vc's wording: agentic-engineering-vc reads each of the 13 shipped images on the cohort's GitLab with read-only glab calls and compares each sha256 with dc's local .sha256 file. dc removes a release-* folder only after a match and on agentic-engineering-vc's word.
- hv, read by 2026-12-01 09:59Z by date -u, in vc's window, on the 0.1.38 cut after pc0138's red lintbats (2 SC1091 notes, kit without -x): "A." Option A: accept the notes as the kit's artefact and cut at main, with no tip change. The cut waits for another team's run 5 END, since a devbin test all takes bats,heavy with no heavy compile beside it. (edited)
- hv, read by 2026-12-01 10:53Z by date -u, in vc's window: "A on rehearsal, A on the subagent cleanup". (1) devbin 0.1.38: rehearse the kovacs leg (release gates --leg kovacs, r0138 kit) before the cut. (2) Intent STb142f54's v1 subagent cleanup goes to rhadamanth-sysadm, gyges-sysadm and kovacs-sysadm now.
- hv, read by 2026-12-01 10:57Z by date -u, in vc's window: "yes on the rmdir". On intent-vc's ask, rmdir ~/.local/share/intent/agents on rhadamanth, gyges and kovacs, routed to the three sysadms.
- hv, read by 2026-12-01 11:29Z by date -u, in vc's window: "the rehearsal driver is approved in dc's window". devbin-dc starts run-r0138.sh (79203121) for ask 01M8RKTH4M4ATPMKDF39BJAS23. It waits for the Desk's grant, alone, after Intent's 3.6.0 final booking.
- hv 2026-12-02 03:13Z by date -u, in vc's window: 'land u0139m'. A release candidate runs Ubuntu, ShellCheck and WSL; macOS CI runs on workflow_dispatch only, and the cut's local gates on rhadamanth are the release's macOS leg (issue Ie737547). Supersedes decision 81's 'whole matrix' for candidates and decision 32's macOS-on-candidates.
- hv 2026-12-01, first-hand in vc's window (read by 15:59:37Z by date -u): after a release, devbin, Molt and Intent push to local and upstream only, then send the client-facing sc seat the tag and sha; that seat pushes the client sandbox, the third remote. Records never name the client. (edited)
- hv 2026-12-01, first-hand in intent-vc's window (before 17:18Z), carried estate-wide: before any release that changes a UI (help page, command output, a page), put a local build in front of hv to try.
- hv, read by 2026-12-02 07:30Z by date -u, in vc's window: 'desk role, Gladstone, option A, go on Molt / Yep. gladstone-desk it is.' and 'I want to do the Molt change first so that I can start gladstone-sc asap.' (1) The Desk moves from devbin-vc to a dedicated estate seat, gladstone-desk (role desk, home ~/Devel/agt/gladstone-desk), which owns no project; devbin-vc then works devbin only. (2) Molt adds the desk role to molt agent first; molt-vc has the GO. (3) CI runs only on release tags (v*) and on demand through a bin/devbin ci verb (workflow_dispatch), no branch pushes; macOS release artefacts are built, signed and notarised on rhadamanth; the tag list is held in one place in devbin and swept to every project. It rides devbin 0.1.39.
- hv in devbin-vc's window, read by 2026-12-02 10:40Z by date -u: 'go on 0.1.39'. Development of devbin 0.1.39 starts. It carries I951f46a (landed), dc's landed changes and issue I811bd27 (CI on v* tags and workflow_dispatch only, bin/devbin ci, the cut starts its candidate's run itself, one tag list swept to every project; decision 444). cc builds the code with its callers in dc's files; dc writes the docs and reads cc's changes; slots come from gladstone-desk. The cut still needs hv's word.
- hv in devbin-vc's window, read by 2026-12-02 10:42Z by date -u, hv's words: 'Ok, go. You have my word. Or pre-approval for my word when it is needed.' This answers vc's list of three items that waited for hv. vc's reading: (1) devbin 0.1.39: vc may cut it (bin/devbin release v0.1.39) after a green pre-cut run at the tip on a slot from gladstone-desk, push main and the tag to local and upstream, send the client-facing sc seat the tag and sha (decision 442), and run the sweep, with each project's push by its own rules. (2) The CLAUDE.md/AGENTS.md upgrade for Intent 3.6.1 (intent claude upgrade --apply --skip-settings) goes with the cut, by dc. (3) A relay by gladstone-desk of hv's words, with their time, is hv's word. Decision 381 extends to every vc: each vc may push a commit that touches only its own intent/whiteboard/, the canon events its verbs write, intent/.canon/ and intent/st/, after a clean client-name scan. Code, config and other paths still need hv's word. A project's stricter rule stands, eg Gtools decision 73. The pre-approval covers the 0.1.39 cycle only. A red gate, a change of scope, and acts on kovacs or gyges still go to hv.

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
