# homebrew-tap ledger

Open items and decisions for `sheatsley/tap`. Keep in sync with the Stagehand project ledger.

## Open

- [ ] Confirm whether `brew audit` accepts Stagehand's build-from-source formula (outcome not recorded). Ryan decides. If it's rejected, adjust the formula or keep only the cask, with the fix made in stagehand's `packaging/homebrew/`, not here.

## Decisions

- gtok's formula (build from source, added in PR 2 at v0.1.0) is published by gtok's `scripts/update-tap.sh` from its `packaging/homebrew/gtok.rb`; gtok keeps this tap's README and CLAUDE.md current for it.
- Casks and formulas are generated from each app repo's `packaging/homebrew/` by its `scripts/update-tap.sh`; never edited here by hand or through GitHub's web UI.
- Commits on `main` are signed by Ryan's key. Cloud sessions draft PRs and Ryan merges them with `prmerge`.
- Checks run locally with `make check`; no GitHub Actions.
- Apple Developer account is deferred, so packages stay ad-hoc signed and an official `homebrew/cask` entry waits on notarization and notability.
