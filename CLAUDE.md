# CLAUDE.md

This is `sheatsley/homebrew-tap`, the Homebrew tap `sheatsley/tap`. It holds casks (`Casks/`) and formulas (`Formula/`) for Ryan's apps, all targeting Apple silicon Macs. Today that is Stagehand (cask only; its build-from-source formula was dropped after 0.2.0), gtok (build-from-source formula) and ledgerdemain (build-from-source formula with a `brew services` service).

Branches, pull requests and issues live on Gitea (`sheatsley/homebrew-tap`), and open work is in the issues. Gitea passes `main` on to GitHub, which is the copy Homebrew taps. `ledger.md` holds only the items waiting on Ryan, for his Reminders sync.

## Commands

Run these on a Mac with Homebrew. They are the same checks Homebrew's CI runs, done locally (no GitHub Actions):

- `make check`: `brew style`, `brew readall`, `brew audit --strict --online`, and `brew livecheck` on every formula and cask.
- `make check-new`: also runs `brew audit --new`, the stricter audit used for submissions to Homebrew itself. Its failures are reported but don't fail the run; the output is the to-do list for an upstream submission.
- `make check-install`: also installs, tests, and uninstalls each package (skips ones already installed).
- `make hooks`: enables `.githooks/pre-push`, which refuses unsigned commits and runs `make check` before every push.

`scripts/check.sh` does the work. If this checkout isn't the one Homebrew tapped, it links it in under a temporary tap name for the run.

## Rules

- **Signed `main`.** Every commit on `main` is GPG-signed by Ryan with key `D4FA4A5C5DA6CCB90433D9921A2405C9E6BFBE34`. The app repos' bootstrap and `update-tap.sh` refuse an unsigned tap `HEAD`. Changes reach `main` in one of two ways:
  - an app's local release (`scripts/update-tap.sh` in that app's repo), which commits and signs on Ryan's Mac; or
  - a pull request from a feature branch, which Ryan merges with `prmerge` so the commit on `main` is signed by him. Claude uses this path and never pushes to `main` itself.
- **`main` reaches GitHub only through Gitea.** Push to Gitea, from a clone whose `origin` is Gitea (`~/repos/homebrew-tap`), never from Homebrew's own clone (`brew --repository sheatsley/tap`), whose `origin` is GitHub. A commit that only GitHub has stops the copy. Stagehand's `update-tap.sh` still defaults to Homebrew's clone, so run it with `STAGEHAND_TAP_DIR=~/repos/homebrew-tap` until issue 1 in `sheatsley/stagehand` is settled.
- **Casks and formulas come from the app repos.** Each app's `packaging/homebrew/` holds the templates, and its `scripts/update-tap.sh` fills them in and commits them here. Never edit `Casks/*.rb` or `Formula/*.rb` here by hand, and never commit through GitHub's web interface. Fix tap problems in the app repo's `packaging/homebrew/` and rerun its `update-tap.sh`. Changes to this repo's own files (README, scripts, Makefile, this file) go through a PR.
- **Homebrew 6 trust.** Homebrew 6 ignores untrusted taps, so users (and `scripts/check.sh`) need `brew trust sheatsley/tap`. Brewfiles declare `tap "sheatsley/tap", trusted: true`.
- **Stay compliant with Homebrew's rules** (style, audit, livecheck) so packages can move upstream. The long-term goal is an official `homebrew/cask` entry for Stagehand, which is blocked on notarization (Apple Developer account deliberately deferred; apps stay ad-hoc signed) and notability.
- **License.** The tap is BSD 2-Clause, like Homebrew; each package keeps its own license.

## Ryan only

Claude's VM runs Linux without Homebrew and can't sign as Ryan. Give Ryan the exact command and work from its output.

- **Checks:** `make check`, `make check-new` and `make check-install` need a Mac with Homebrew. To check a pull request before merging: `git fetch origin && git switch --detach origin/claude/<topic> && make check`, then `git switch main`.
- **Publishing a cask or formula:** each app's `scripts/update-tap.sh` needs Homebrew and Ryan's GPG key on the YubiKey.
- **Installing, upgrading and trusting:** `brew install`, `brew upgrade`, `brew tap` and `brew trust`.
- **`make hooks`** in Ryan's clone.
- **GitHub and upstream:** repository settings, and submissions to Homebrew.

## Decisions

- Stagehand is cask only (2026-12-10). Its formula passed `brew audit` but could never go upstream, since Stagehand ships a prebuilt app. No `tap_migrations.json` entry for formula users; Ryan sees no users beyond himself.
- gtok's formula (build from source, added in PR 2 at v0.1.0) is published by gtok's `scripts/update-tap.sh` from its `packaging/homebrew/gtok.rb`; gtok keeps this tap's README and CLAUDE.md current for it.
- ledgerdemain's formula (build from source, first published at v0.1.0 on 2026-12-11) works the same way, from its `packaging/homebrew/ledgerdemain.rb` and `scripts/update-tap.sh`. It has a `service` block (`ledgerdemain watch`), so `brew services start ledgerdemain` runs it in the background.
- Checks run locally with `make check`; no GitHub Actions.
