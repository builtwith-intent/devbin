---
node: hv
name: Hypervisor
role: hypervisor
session_id: 13270b02-fc50-4d4e-9ce3-c73346487bcb
heartbeat_at: 2026-10-29 19:31Z
status: active
focus: "devbin 0.1.18 is published, devbin's first public release; the queue is intent/wip.md."
claims: []
---

# Hypervisor (hv)

## DOING

_(none)_

## TODO

_(none)_

## Holds

_(none)_

## Standing directives

- **The next thread is hv's to set. Do not start one uninvited.** ST0001 and ST0002 both closed 2026-08-10.
- **Issues for maintenance-class work found during normal work. At a close-out, each open or owed item moves into a future, unstarted thread or work package** (hv, 2026-11-27, by AskUserQuestion in vc's window: 'Amend it'; vc decision 343). A project with no `intent/issues/` directory yet still manages issues that way. (edited)
- **Every migrated project is live.** Switches, deletions, publishing and deploy-affecting changes stay behind hv's explicit go. Full suites on the second fleet are the agent's to run.
- **At Lamplight, `test all` and the full mix leg are hv-run, never agent-run** (2026-08-09). That prohibition does NOT extend to the second fleet.
- **Do not touch Multiplyer again.** EOL, moved to `_Archive`; the salvage became Riffle.
- **Whiteboard matter reaches hv only through vc.** A write to `hv/inbox.<node>.md` is the record; vc surfacing it is the delivery. Not delivered until surfaced.
- **bash >= 5 is the floor** (issue 0022, reversing D9). macOS's `/bin/bash` 3.2.57 is refused, not targeted.
- **Cross-estate citations are qualified**: `<project>#NNNN` for issues, `<project>/<node>` for monikers, lowercase by definition. Unqualified stays legal same-repo.
- **Intent's devbin use is transitional**, dissolving at Intentv3's native Rust CLI. No durable machinery for its divergence.
- **vc commits the sweep pathspec in every tree** when a fleet sweep runs.
- **A guard body resolved live out of `INTENT_HOME` is EXEMPT from the pre-notice reservation** (ruled 2026-09-03 09:15Z, on vc's escalation of 2026-08-27). The reservation on fleet-blast-radius changes stands for everything else. It cannot bind here because **the commit IS the rollout**: there is no window between landing such a change and it being in force across every consuming estate, so no announcement can precede it and _sequence it and tell hv first_ is not a thing anyone can do. The 120s-to-0 tolerance change is ratified after the fact. **Report such a change promptly; do not hold it for permission that cannot arrive in time.** Attached and NOT fixed by this: `pre-commit.intent` in every estate is byte-identical to Intentv2's template, no v3 verb writes that file, and Intentv2 is frozen -- so the guard BODIES move with no ceremony available while the CARRIER cannot move at all.
- Intentv2 and Multiplyer are DEAD. Ignore them entirely -- no scans, no sweeps, no counts, no reports, no re-verification (hv, 2026-09-22: "Intentv2 and Multiplyer are dead. Ignore those entirely. I don't want a second of time wasted on them"). This extends directive 5, which stays as the record of Multiplyer's EOL. The census still lists _Archive/Intentv2; exclude it without discussion.
- Batch releases. A release is not cut for a minor thing on its own, and the next release carries everything open, so there is no per-issue scheduling question to put to hv. hv, 2026-09-23 09:20Z, on 0.1.8: "EVERYTHING is going into the next release. I don't want to be constantly making new releases for minor things. Just ship the lot in the next release. The end." hv restated it for every project on 2026-12-11, relayed verbatim by gladstone-desk and read by 12:56:50Z by the Desk's date -u: "Can you reiterate to all Claudes that we are not doing multiple stupid bitty releases. We do a single release per project for any material piece(s) of work and we get as much of the outstanding work as we can into that release so that we don't spend all of the time doing releases and none of the time doing actual work. I expect that all of the projects doing releases here now should get everything that they can that is outstanding into the _next_ release, not into 16 tiny releases that take 45 weeks to get done." The Desk's terms for each vc: list what is outstanding and ready, or close to ready, for the next release, and bundle it. Do not cut a release for one small item when more is near. A change to a release that hv has ruled on goes back to hv as a question, with options. (edited)
- A CLIENT's name, or the name of a client's project, never appears anywhere in devbin: the tree, issues, boards, canon events, commit messages or release notes (hv, 2026-10-05: "mentioning CLIENT names and projects is an UNFORGIVABLE FIRING SQUAD offence"). A session named after client work is a client name too; in devbin's record it is "another estate's session". hv's own projects may be named in docs and commits, but never by their local directories, never as a dependency, and never in shipped code (bin/devbin and lib/).
- Anything released through Homebrew follows dev, opt, brew as dev, stage, prod (hv, 2026-10-24): the maintainer works in a dev checkout, publishes a working copy to opt to keep the bleeding edge (dev) apart from what works (opt), and the brew formula is the one prod publish. A user installs from brew and seeds projects from the brew install; dev and opt are maintainer-only, named only where a doc speaks to the maintainer of a dev checkout, never as the way a user installs. Applies to devbin, Intent, Utilz and every other formula.
- **Intent's source index comes first for all source code** (hv, first-hand in intent-vc's window, read there by 2026-12-07 18:55Z, Intent's hv directive 4; relayed by gladstone-desk at 18:56:26Z). hv's words: "it is _critical_ that Claudes use this index for all source code forms." Every Claude loads the index tools at session start and after each compact: ToolSearch "select:mcp__intent__intent_search,mcp__intent__intent_index_status". It asks the index first: kind def with the name for a definition, context with the name for its callers, and outline with a file for its symbols. It uses grep only where the answer says complete: false, or for text that is not source (logs, command output, prose). Two notes from the Desk, the same evening: set lang on a def or context question, so that the complete flag speaks for that language alone. The second note is in the words of the Desk's ruling with the Pen, 2026-12-11 12:56:17Z by its date -u, after vc measured function locals that answered complete: true with 0 hits: "Until Intent's index holds every name a shell script declares (function locals included) and reports no parse error for the file, grep each shell, zsh or extensionless-script name, whatever the flag reads, because an answer can read complete: true with 0 hits for a name that such a script defines." The Desk ends the note when intent-vc reports the index fixed. (edited)
- **Anything hv runs goes into a script file, and its run line is typed into a plain shell for hv to start with Return** (hv, in the Desk's window, read there by 2026-12-17 20:55:37Z by the Desk's date -u, relayed verbatim by gladstone-desk). hv's words: "pleasse let all VCs know that if i need to run anytning then it needs to go into a script file and then have the running of that acript typed into a terminal so i can run it by pressing return". The Desk's terms: type the line that runs the script (eg `zsh /path/to/script.zsh`), with no Enter, into a plain shell, never a Claude pane, and tell hv which terminal. hv presses Return. A seat that cannot type into a Herdr terminal sends the Desk the script's path and the terminal it wants, and the Desk stages the line. In devbin, a seat sends such a command to vc, and vc puts it to hv this way.

## Watch-outs

- **A ruling about one project is not a fleet ruling.** The same call was right for one project and wrong for another inside a day. The general form of this and every other lesson is in `intent/llm/LESSONS.md`.
- hv's TODO is an index; intent/wip.md is the queue. (edited)
- Re-drive guards only in a quiet tree: under live peers an arm aborts on their staged paths and the drive reports more coverage than it got. (edited)

## Decisions

- Rulings before 2026-08-24 are D1 to D25 in ST0001's design: intent st show ST0001 design. (edited)
- dc does devx work (hv, 2026-09-16); where the line with cc falls is hv's to draw. (edited)

---

_Generated by Intent v3 from the whiteboard model. Do not edit this file -- it is rendered from the model, and `intent doctor` reports any hand-edit as skew._
