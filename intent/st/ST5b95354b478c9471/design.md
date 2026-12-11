# ST5b95354 design: devbin moves to the builtwith-intent org

vc surveyed this on 2026-12-11, between 04:29Z and 04:34Z by date -u, with `git grep` over devbin's tree, `rg` over hv's other projects, `gh` on GitHub, and a read of Homebrew's own code. dc's read-only census of the tree, made at 04:32Z, agrees with section 4 line for line. Each fact below comes from that survey. vc changed sections 6 to 9 and added section 11 at 04:41Z by date -u, for the Desk's order of 04:39Z and molt-vc's joint plan.

## Packages

Each package's title starts with its label.

| Label | Package                     | Title                                                     |
| ----- | --------------------------- | --------------------------------------------------------- |
| A     | ST5b95354b478c9471/44a6f047 | devbin's tree names the builtwith-intent home             |
| B     | ST5b95354b478c9471/2e46a1e9 | GitHub: the repo and the tap transfer to builtwith-intent |
| C     | ST5b95354b478c9471/dd31c5d4 | Each machine moves to the new tap and the new remote      |
| D     | ST5b95354b478c9471/4023eadc | The tap's formula names the new home                      |
| E     | ST5b95354b478c9471/e0564157 | Other projects' teams hear of the move                    |

## 1. The names

| What                       | Now                                                         | After                                                        |
| -------------------------- | ----------------------------------------------------------- | ------------------------------------------------------------ |
| Source repository          | github.com/matthewsinclair/devbin                           | github.com/builtwith-intent/devbin                           |
| Tap repository             | github.com/matthewsinclair/homebrew-devbin                  | github.com/builtwith-intent/homebrew-devbin                  |
| Tap name                   | `matthewsinclair/devbin`                                    | `builtwith-intent/devbin`                                    |
| Formula                    | `matthewsinclair/devbin/devbin`                             | `builtwith-intent/devbin/devbin`                             |
| `release.repo`             | `matthewsinclair/devbin`                                    | `builtwith-intent/devbin`                                    |
| The tap that a cut pushes  | `ssh://git@github.com/matthewsinclair/homebrew-devbin.git`  | `ssh://git@github.com/builtwith-intent/homebrew-devbin.git`  |
| devbin's `upstream` remote | `git@github.com-matthewsinclair:matthewsinclair/devbin.git` | `git@github.com-matthewsinclair:builtwith-intent/devbin.git` |

The repository names stay `devbin` and `homebrew-devbin`. The SSH host alias `github.com-matthewsinclair` stays, because it names hv's key, and hv's account is an admin of the org. The `local` and `archive` remotes are Dropbox paths, and they stay.

`lib/cmd/formula` derives the tap that a cut pushes from `release.repo` (`default_tap`): `homebrew-<name>` under the release repository's owner. So no shipped file (`lib/`, `bin/devbin`) names the tap's owner, and the change to `release.repo` moves the tap with it.

## 2. The method: a GitHub transfer

Both repositories move by GitHub's transfer, as Intent's did. Nobody makes a new repository and pushes to it. A transfer moves the issues, the releases, the stars and the watchers, and every old link redirects, git clone, fetch and push included. A repository made at an old location ends its redirect, so nobody makes `matthewsinclair/devbin` or `matthewsinclair/homebrew-devbin` again.

GitHub's state, read with `gh` by vc between 04:29Z and 04:32Z by date -u:

- `matthewsinclair/devbin` is public. Its default branch is `main`, and its newest releases are v0.1.41, v0.1.40 and v0.1.39. Its homepage field is empty.
- `matthewsinclair/homebrew-devbin` is public, with the description "Homebrew tap for devbin".
- Neither repository has a ruleset, branch protection, an Actions secret, a variable, a webhook, a deploy key or an environment. Each has Actions on, all actions allowed, and the default workflow permission read.
- The org builtwith-intent is on the free plan. It requires two-factor authentication, its default repository permission is read, and it holds intent, homebrew-intent and .github.
- `gh` is logged in as hv's account, with the scopes `admin:org`, `repo` and `delete_repo`.

So nothing in GitHub's settings must be made again after the move. WP B reads the settings again after it.

## 3. Homebrew: each machine moves to the new tap

Homebrew moves a tap whose repository moved, by its own code (`Library/Homebrew/tap.rb`, `update_remote_from_git_redirect!` and `apply_redirected_remote!`, read in Homebrew 7.0.20 on 2026-12-11). When git prints "redirecting to <url>" during `brew update`, Homebrew renames the tap, sets the new remote and rewrites the receipts of the installed formula. The keg stays in place, so `bin/devbin` in every project keeps its install. On rhadamanth this moved Intent's tap on 2026-12-10.

Two facts from that code change the plan for devbin:

1. **git prints the redirect only over https.** rhadamanth's devbin tap fetches from `ssh://git@github.com/matthewsinclair/homebrew-devbin.git`. Over ssh, GitHub serves the moved repository with no message, so `brew update` does not move that tap. Before the update, the machine sets the tap's `origin` to `https://github.com/matthewsinclair/homebrew-devbin.git`. Then `brew update` sees the redirect and moves the tap. Molt's and Intent's taps on rhadamanth fetch over https already.
2. **A trust of the new name before the move stops the move.** Homebrew refuses the automatic redirect when the destination already has a trust entry. So the machine runs `brew trust` only after the update.

The plan for one machine:

1. Read the tap's remote: `git -C "$(brew --repository matthewsinclair/devbin)" remote get-url origin`. If it is an ssh form, set it to the https URL above.
2. Run `brew update`. It moves every redirected tap in one run, so Molt's tap moves in the same step.
3. Run `brew trust builtwith-intent/devbin`, and the same for Molt's new tap.
4. Check: `brew info devbin` names the tap `builtwith-intent/devbin`, `devbin --version` runs, and `$(brew --repository builtwith-intent/devbin)` has the https remote of the new home.

The fallback, if `brew update` refuses the redirect: uninstall devbin, untap `matthewsinclair/devbin`, and install `builtwith-intent/devbin/devbin` by its full name. The keg is out for that time, so every `bin/devbin` on that machine fails. The fallback runs only in a quiet window, with no devbin run on that machine.

## 4. devbin's tree (WP A)

### What changes

Eight files. No file in `lib/` or `bin/devbin` changes.

Build and release:

- `bin/.devbin/config.yaml`: `release.repo` becomes `builtwith-intent/devbin`.
- `packaging/homebrew/devbin.rb`: `homepage` and `url`.
- `docs/releasing.md`: the tap's name.
- `docs/configuration.md`: the `repo:` of the example block, which the text says has the shape of devbin's own block.

Docs:

- `README.md`: the `brew tap` and `brew install` lines, and the tap's name. A short note tells an existing user how to move: `brew update`, then `brew trust builtwith-intent/devbin`, in that order, with the https step of section 3 for a tap that fetches over ssh.
- The next release note says that devbin moved, and how a user moves to the new tap. dc writes it where the project keeps unreleased notes. Earlier entries stay.

Tests that pin the old name:

- `tests/unit/documentation.bats`: the README's install line, in three places.
- `tests/unit/formula.bats`: the template's url (test 0240), `source_cask_checkout`, and test Ida1ed53.
- `tests/lib/release_fixtures.bash`: `with_formula`, which writes the fixture's own url over the template's.

Three of these fixtures match the template's url by its literal text, and their `perl -pi` exits 0 when nothing matches. By dc's reading, a missed fixture goes red, not green, because render refuses a url that names another repository (issue Ida1ed53). dc proves that red first, on the template change alone. dc may match the owner by a pattern there, so that a later move changes only the template and the config.

The tap's README names no owner ("Homebrew tap for devbin"), so it does not change.

### What stays, and why

- hv's address `hello@matthewsinclair.com`: the release trailer in `bin/.devbin/config.yaml` and `usage-rules.md`. It names hv, not the repository.
- History: earlier `CHANGELOG.md` entries, `RELEASES/<version>.md`, thread records, issues, boards and canon events. They record what was true, and the redirect keeps their links working.
- The view of the closed issue I7ceaaf4, which the next `intent organize --apply` removes.
- The README's section "Moving to the builtwith-intent tap" names the old tap and its https address on purpose: an existing machine needs them to move (dc's finding, 2026-12-11 04:56Z).
- The org's profile README (builtwith-intent/.github) is Intent's page. GitHub lists the moved repositories on the org's page by itself.

### The check

After WP A, a `git grep` of devbin's tree for `matthewsinclair/devbin`, `matthewsinclair/homebrew-devbin` and `github.com/matthewsinclair` finds only what "What stays" keeps.

### Proof

One bank, one proof, in a light Desk slot: the changed arms of `formula.bats` and `documentation.bats` whole, each test that reads a changed doc, then the treescan arms. Each changed arm is seen red on the old input first.

### Timing

dc banks WP A in its scratch after hv's review. vc lands it after WP B's transfer, so that no committed line names a repository that does not exist yet. The push of main follows at once, in the same window.

## 5. The tap's formula (WP D)

The tap's devbin.rb today is the 0.1.41 render: `homepage` and `url` name `matthewsinclair/devbin`, with tag v0.1.41 and revision 95e7e92e763f2c8978a3391ff2e3b22e8f3dcc3d. Brew clones that url through the redirect, so the formula works after the transfer with no change.

The template and `bin/.devbin/config.yaml` have not changed since v0.1.41. So after WP A lands, `bin/devbin formula publish` renders v0.1.41 again with the new `homepage` and `url`, clones the new tap (derived from `release.repo`), commits and pushes it. The tag and the revision stay, so no machine upgrades. The check: the tap's new commit changes those two lines and no other. This push is the first proof of the derived tap at the new home, before any cut needs it. No release is cut (hv directive 13).

`formula publish` takes its yes only from a person at a terminal: it reads `/dev/tty` and has no `--yes` (dc's read, 2026-12-11 04:56Z). So hv runs it, in a terminal tab in devbin's canon, after vc lands WP A and pushes main, and types y (vc decision 509, hv's choice in molt-vc's dialog at 05:03:46Z by molt-vc's date -u). dc's bank renders v0.1.41 with only the `homepage` and `url` lines changed against the tap's 0.1.41 formula.

## 6. Other projects (WP E)

These files name devbin's old home. Each file has one owner, by the Desk's order (read by 04:39:00Z on 2026-12-11), and devbin's seats write none of them. The redirect keeps each one working until it changes. One notice goes through the Desk for both moves: molt-vc sends it, and it carries this list (WP E).

- The project index: `index.yaml` and `index.data.js`. Molt changes it once, for both moves.
- The Geodica site: its tech page links to devbin's repository. intent-vc changes the sites' content, on hv's word. The notice gives intent-vc the new URLs.
- Arca: the README of `arca_config`. Arca's team decides.
- The client-facing sc seat: the source of the client sandbox's mirror (devbin vc decision 442). That seat changes it, not devbin.
- Herdrtool and Intent: thread records and canon events only. They are history, and they stay.

Intent's notice to devbin (Intent's package ae548aaa) is done. devbin's two live lines that named Intent's old home landed on 2026-12-10 in e23aec8655be: `.github/workflows/tests.yml` and `README.md` name builtwith-intent/intent, and the commit is on upstream. The `CHANGELOG.md` lines that name Intent's old home are history, and they stay (devbin vc decision 502).

Molt's tree and hv's Molt config name nothing of devbin's home, and devbin's tree names nothing of Molt's. So the two moves share no file. They share the window, the machine pass and the notice.

## 7. The order of work: Molt's joint plan

molt-vc owns the one joint plan and the cut-over window for both moves, by the Desk's order. The plan is in Molt's thread ST4a973ea, design sections 3 (the host pass), 7 (the order) and 8 (the joint check), in Molt's repository. devbin-vc agreed it at 04:40Z by date -u on 2026-12-11. devbin's steps in it:

1. Now, with no outward act: dc banks WP A and proves it, in a light Desk slot, unlanded. In the bank, dc renders v0.1.41 and compares it with the tap's formula: WP D's check, made early.
2. hv reviews both threads.
3. On one hv word for both moves, the window:
   1. Nothing runs against the four repositories: no cut, no CI run and no push.
   2. vc transfers `matthewsinclair/devbin` and `matthewsinclair/homebrew-devbin` (WP B), and runs B's checks.
   3. vc points canon's `upstream` at the new home.
   4. vc lands WP A, scans the range for client names, and pushes main to local, then upstream. vc tells the Desk, and the Desk tells hv. hv runs `bin/devbin formula publish` in a terminal tab in devbin's canon and types y (WP D).
   5. molt-vc cuts Molt 1.5.8.
   6. molt-vc runs section 3's host pass on rhadamanth, for both taps at once (WP C).
   7. The joint check, on rhadamanth. vc reads devbin's part: the checks of B, C and D.
4. On hv's word, routed by the Desk: gyges-sysadm and kovacs-sysadm run the same host pass, once for both moves, and read each devbin clone's remote there (WP C).
5. The Desk sends the one notice for both moves (WP E).

devbin's steps need no build or test run, except WP A's bank. WP D is a render and a push.

## 8. Decisions for hv's review

vc's recommendation is first in each.

1. **The method.** (a) Transfer both repositories (recommended): the history, releases, issues and stars move, and old links redirect. vc runs it with `gh`, on hv's word. (b) Make new repositories and push to them: the releases and issues stay behind, and old links do not redirect.
2. **The tap's live formula.** (a) hv runs `bin/devbin formula publish` in the window, after vc lands WP A and pushes main, and types y (recommended): a fresh install then fetches from the new home with no redirect, and the push proves the new tap path now. dc proves the render in its bank first. It costs hv one command and one y. (b) The tap keeps naming the old url until the next devbin release: the redirect serves it, and the first cut proves the new tap path. hv chose (a) (vc decision 509), after the first form of (a), in which vc ran the publish, proved impossible.
3. **Links in other projects.** (a) Each owner changes its own file on the Desk's notice, and history stays (recommended). (b) None change, and the redirect serves them.

## 9. Sizes

| Package                                   | Who                                                                                                        | Size |
| ----------------------------------------- | ---------------------------------------------------------------------------------------------------------- | ---- |
| WP A: devbin's tree                       | dc                                                                                                         | S    |
| WP B: the transfers and GitHub's settings | vc, on hv's word                                                                                           | XS   |
| WP C: each machine                        | molt-vc's host pass on rhadamanth; vc repoints `upstream`; gyges-sysadm and kovacs-sysadm through the Desk | S    |
| WP D: the tap's formula                   | hv in the window, at a terminal; dc proves the render first                                                | XS   |
| WP E: notices to other teams              | molt-vc's one notice through the Desk, with section 6's list                                               | XS   |
| The whole move                            |                                                                                                            | M    |

The move adds no release run. Its proof is WP A's own tests, the checks of B, C and D, and the next cut.

## 10. Risks

- rhadamanth's devbin tap fetches over ssh, so `brew update` alone does not move it. Section 3 sets its remote to https first.
- A trust of the new tap before the update makes Homebrew refuse the move. Section 3 trusts after.
- A repository made at an old location ends the redirect. Nobody makes one.
- The keg is out only in the manual fallback, which runs only in a quiet window.
- Three fixtures match the template's url by its literal text. A miss goes red (issue Ida1ed53), and dc proves that red first.
- The org's defaults apply to the moved repositories. Both match the org's defaults today, and WP B reads them again after the move.
- Each existing user must trust the new tap once, or brew refuses to load devbin from it. The README note and the next release note say so.
- A cut pushes the tap over `ssh://git@github.com/...`, with the default key for github.com, not the alias. WP D's push proves that key reaches the org's tap.

## 11. The mistakes of Intent's move, and devbin's check for each

hv asked the Desk, read by 04:39:00Z on 2026-12-11, that Molt and devbin repeat no earlier mistake and duplicate no work. The Desk named six mistakes of Intent's move. devbin's answer for each, read at 04:39Z by date -u:

1. **A formula or cask named the old tap in its `depends_on` line**, which no redirect covers. devbin's formula has one `depends_on`, "bash", a core formula with no tap name, in the template and in the tap's 0.1.41 render. devbin ships no cask. WP D's check reads the new render again.
2. **A script named the old formula, so a reinstall tapped the old tap again.** No line in `lib/`, `bin/devbin`, `bin/.devbin` or `.github/` names an org's tap or formula, and devbin's brew hints use the short name `devbin`. WP A's check greps the whole tree again at its tip.
3. **A ruleset did not move.** Neither devbin repository has a ruleset or branch protection (section 2). WP B reads the settings and rulesets again after the transfer, and makes again any setting that did not move.
4. **A repository made at an old address ends the redirect.** Nobody makes one (sections 2 and 10).
5. **Intent's notice reached only some teams.** devbin's list is section 6, written at the start. It goes once, in the one notice that molt-vc sends through the Desk.
6. **The client sandbox's mirror names its source.** It is on section 6's list, and the client-facing sc seat changes it, not devbin.

No work is done twice: molt-vc owns the joint plan, the window, rhadamanth's host pass and the notice; each vc changes only its own repositories; the sysadms of gyges and kovacs run one round for both moves.
