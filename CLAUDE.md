# CLAUDE.md

This is `sheatsley/homebrew-tap`, the Homebrew tap `sheatsley/tap`. It holds casks (`Casks/`) and formulas (`Formula/`) for Ryan's apps, all targeting Apple silicon Macs. Today that is Stagehand (cask only; its build-from-source formula was dropped after 0.2.0), gtok (build-from-source formula) and ledgerdemain (build-from-source formula with a `brew services` service).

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
  - a pull request from a feature branch, which Ryan merges with `prmerge` so the commit on `main` is signed by him. Cloud sessions use this path and never sign or push to `main` themselves.
- **Casks and formulas come from the app repos.** Each app's `packaging/homebrew/` holds the templates, and its `scripts/update-tap.sh` fills them in and commits them here. Never edit `Casks/*.rb` or `Formula/*.rb` here by hand, and never commit through GitHub's web interface. Fix tap problems in the app repo's `packaging/homebrew/` and rerun its `update-tap.sh`. Changes to this repo's own files (README, scripts, Makefile, this file) go through a PR.
- **Homebrew 6 trust.** Homebrew 6 ignores untrusted taps, so users (and `scripts/check.sh`) need `brew trust sheatsley/tap`. Brewfiles declare `tap "sheatsley/tap", trusted: true`.
- **Stay compliant with Homebrew's rules** (style, audit, livecheck) so packages can move upstream. The long-term goal is an official `homebrew/cask` entry for Stagehand, which is blocked on notarization (Apple Developer account deliberately deferred; apps stay ad-hoc signed) and notability.
- **License.** The tap is BSD 2-Clause, like Homebrew; each package keeps its own license.

## Ledger

`ledger.md` tracks this repo's open items and decisions. Keep it in sync with the Stagehand project ledger.
