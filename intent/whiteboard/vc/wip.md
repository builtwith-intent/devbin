---
node: vc
name: Validation Claude
role: validation
session_id: ff5a81c6-5f67-46b3-891c-26a0357bc321
heartbeat_at: 2026-12-05 09:06Z
status: active
focus: "Today's work under decision 475: cc runs the scratch citation audit; the push of main, Ia1c22e3's owner, the 4a67d368 reword, ST30b816f and ST0006 wait for hv"
claims: []
---

# Validation Claude (vc)

## DOING

_(none)_

## TODO

- Cybri keeps two local refs in devbin's canon, refs/keep/cybri/howto-run1 (b75db8b480db) and howto-run2 (2e26e1949b97). Its spike has ended (cybri-vc, 2026-12-03, read by 15:36Z by date -u), but its tests/step1.bats still replays from a devbin repository that holds both, so cybri-vc asks vc to keep them, and they cost nothing. Delete them only on cybri-vc's word. (edited)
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
- hv's ruling, recorded 2026-11-23 11:31Z by date -u, relayed by intent-vc from Intent's hv decision 80 (2026-11-21, hv's words: "Crack on, tell me when it's ready to push, and you have the authority to push as needed.") and hv's first-hand word in intent-vc's session today ("yes, push everything to their remotes."): intent-vc pushes Intent's main itself, local then upstream, after a green build all at that HEAD. This replaces decision 76's push-by-devbin-vc; the Desk still books the build.
- hv 2026-11-24 17:16Z, live in devbin-vc's session, hv's choice of vc's option: for Intent, rhadamanth's local macOS leg is the macOS proof of a cut. intent-cc drops macOS from Intent's candidate CI (tests.yml test-macos, rust.yml's matrix); workflow_dispatch keeps macOS. Intent 3.5.3 is re-cut on that main. This changes decision 81's whole-matrix rule for Intent only.
- hv in devbin-vc's window, read by 2026-11-29 05:45Z by date -u, under devbin-vc's line '> devbin push': 'Sure do it. You have blanket approval to push intent/whiteboard commits on any project.' vc's reading: devbin-vc may push any commit that touches only a project's intent/whiteboard/ files and the canon events that the whiteboard verbs wrote with them. It pushes fast-forward, to the project's named remotes, after a clean scan of the commits' messages and diffs, with no further word of hv. A commit that touches any other path still needs hv's word. A project's own stricter rule stands until hv changes it, eg Gtools hv decision 73, which keeps each Gtools push to hv's word in gtools-vc's window. devbin-vc pushed devbin's 14 board commits to local and upstream at 05:46Z by date -u, after a clean scan: both remotes are at dfd027d43d4a.
- hv in devbin-vc's window, read by 2026-11-29 10:34Z by date -u, hv's words: 'btw i can only see rhad feom here so if gyges or kovacs need something then route it thru devbin-vc'. vc's reading: from where hv works now, hv sees only the windows on rhadamanth, so the route of vc decision 370 is back. Each matter on gyges or kovacs that needs hv goes to devbin-vc. devbin-vc puts it to hv in its own window, with its context, the question and the options, and relays hv's answer to the sysadm word for word, with its time. A sysadm waits for no answer in its own window. A Cybri matter still goes to cybri-vc, whose window is on rhadamanth. vc told gyges-sysadm, kovacs-sysadm and cybri-vc. kovacs-sysadm is back (10:35:06Z): policy 2cda3b16, cybrid active, 6 jobs, no cymgr unit, NTP synced, no change since fold 13; it holds until hv's go on Cybri's host bank.
- hv in devbin-vc's window, read by 2026-11-29 19:27Z by date -u, hv's words: 'can you also ask the non-pushed repos to also check in and conmit snd push at their next push'. vc's reading: in each project where the devbin 0.1.37 sweep committed and devbin-vc did not push (Cybri, Gtools, Intent, Molt, Utilz, Pipeliner and Arca/arca_catalog/ex), its vc commits its open work and, at its next push, pushes main with the sweep commit, by the project's own push rules, and tells devbin-vc. cybri-vc is told live. The vcs that do not run read it in part 4 of the estate plan at their next start. Cards has no remote, so hv decides whether it gets one.
- hv, read by 2026-11-30 16:34Z by date -u, in vc's window, hv's words: "devbin-vc has The Pen and The Desk. I will be remote, available via Herdr on iOS." The pen never reaches what hv keeps: pushes, cuts, deploys and kovacs or gyges acts still need hv's word.
- hv, read by 2026-11-30 18:03Z by date -u, in vc's window, hv's words: "ok that's great and _much_ more efficient. we should do that process from now on". Standing: the estate fold+compact cycle runs through Herdr. After each team's FOLDED, vc types /compact, presses Enter, waits, then sends /in-session in each of that team's Claude windows (~/Devel/scratch/devbin-vc/20261130/compact-cycle.zsh); never vc's own window, which hv compacts last.
- hv 2026-12-02 03:13Z by date -u, in vc's window: 'land u0139m'. A release candidate runs Ubuntu, ShellCheck and WSL; macOS CI runs on workflow_dispatch only, and the cut's local gates on rhadamanth are the release's macOS leg (issue Ie737547). Supersedes decision 81's 'whole matrix' for candidates and decision 32's macOS-on-candidates.
- hv 2026-12-01, first-hand in vc's window (read by 15:59:37Z by date -u): after a release, devbin, Molt and Intent push to local and upstream only, then send the client-facing sc seat the tag and sha; that seat pushes the client sandbox, the third remote. Records never name the client. (edited)
- hv 2026-12-01, first-hand in intent-vc's window (before 17:18Z), carried estate-wide: before any release that changes a UI (help page, command output, a page), put a local build in front of hv to try.
- hv, read by 2026-12-02 07:30Z by date -u, in vc's window: 'desk role, Gladstone, option A, go on Molt / Yep. gladstone-desk it is.' and 'I want to do the Molt change first so that I can start gladstone-sc asap.' (1) The Desk moves from devbin-vc to a dedicated estate seat, gladstone-desk (role desk, home ~/Devel/agt/gladstone-desk), which owns no project; devbin-vc then works devbin only. (2) Molt adds the desk role to molt agent first; molt-vc has the GO. (3) CI runs only on release tags (v*) and on demand through a bin/devbin ci verb (workflow_dispatch), no branch pushes; macOS release artefacts are built, signed and notarised on rhadamanth; the tag list is held in one place in devbin and swept to every project. It rides devbin 0.1.39.
- hv in devbin-vc's window, read by 2026-12-02 10:42Z by date -u, hv's words: 'Ok, go. You have my word. Or pre-approval for my word when it is needed.' This answered vc's list of items that waited for hv. Scope, hv's words relayed by gladstone-desk, read by 10:45:49Z by date -u: 'I meant for that immediate next task. :)' So the pre-approval does not stand. The 0.1.39 cut, its pushes, and any later push, cut or deploy still need hv's word. What stands: (1) The CLAUDE.md/AGENTS.md upgrade for Intent 3.6.1 has hv's word; dc waits for hv's yes in dc's own window, by dc's rules. (2) A relay by gladstone-desk of hv's words, with their time, is hv's word. (3) Decision 381 extends to every vc: each vc may push a commit that touches only its own intent/whiteboard/, the canon events its verbs write, intent/.canon/ and intent/st/, after a clean client-name scan. Code, config and other paths still need hv's word. A project's stricter rule stands, eg Gtools decision 73. (edited)
- hv, 2026-12-05 09:05:43Z by date -u, relayed by gladstone-desk (a relay with its time is hv's word, decision 446(2)), hv's words with the client's name left out: "Ok, crack on now. Leave the [client] work, just focus on my stuff for now." The Desk hold was released at 09:05:21Z. vc's reading: devbin goes on with work that needs no further word from hv; first, cc's scratch citation audit of ~/Devel/scratch/devbin-cc (M). Still with hv: the push of main (todo 248), the owner of Ia1c22e3, the reword of 4a67d368, and ST30b816f and ST0006. Recorded 2026-12-05 09:06Z by date -u.
- hv in devbin-vc's window, read by 2026-12-05 10:10:55Z by date -u, hv's words: "push devbin main". devbin-vc pushed main fast-forward from 0cabd9ef to dff3c55b (18 commits past v0.1.40) to local and upstream, after clean scans of the commits' messages, added lines and paths with the Desk's dlscan.sh push and devbin's dlscan.sh. git ls-remote shows both remotes at dff3c55b at 10:11:36Z. This closes todo 248.
- hv in devbin-vc's window, read by 2026-12-05 10:35:57Z by date -u, hv's words: "Ia1c22e3: does it matter? Cc?". vc's reading, given to hv with the override words ("dc" or "refuse"): cc owns Ia1c22e3. The check goes in check toolchain (lib/cmd/check), reads the pin from .github/install-shellcheck.sh, and warns and goes on when the version on PATH differs. cc starts it after its scratch citation audit; it rides the next release, with an arm red before green.
- hv in devbin-vc's window, read by 2026-12-05 10:36Z by date -u, hv's words: "4a67d368: ok, leave it". Commit 4a67d368 keeps cc's fold 42 message over dc's two board files. No reword and no history rewrite. It is pushed in dff3c55b's history.
- hv in devbin-vc's window, read by 2026-12-05 10:37Z by date -u, hv's words: "ST30b816f and ST0006: park them for now". Both threads stay parked; no seat starts them until hv schedules them.
- hv in devbin-vc's window, read by 2026-12-05 10:42:26Z by date -u, hv's words: "push the board commits and the cybri tags". devbin-vc pushed main dff3c55b..a5cfd503 (four board commits) to local and upstream, and pushed two tags to upstream only: cybri/howto-run1 at b75db8b480db and cybri/howto-run2 at 2e26e1949b97 (Cybri hv decision 173), with no branch change. All scans clean. git ls-remote confirmed all at 10:42:45Z. The refs/keep/cybri refs stay (todo 233).

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
