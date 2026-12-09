# homebrew-tap ledger

Open items and decisions for `sheatsley/tap`. Keep in sync with the Stagehand project ledger.

## Open

- [ ] Confirm whether `brew audit` accepts Stagehand's build-from-source formula (outcome not recorded). Ryan decides. If it's rejected, adjust the formula or keep only the cask, with the fix made in stagehand's `packaging/homebrew/`, not here.
- [ ] gtok will add a formula here (from gtok's own `packaging/homebrew/`).

## Decisions

- Casks and formulas are generated from each app repo's `packaging/homebrew/` by its `scripts/update-tap.sh`; never edited here by hand or through GitHub's web UI.
- Commits on `main` are signed by Ryan's key. Cloud sessions draft PRs and Ryan merges them with `prmerge`.
- Checks run locally with `make check`; no GitHub Actions.
- Apple Developer account is deferred, so packages stay ad-hoc signed and an official `homebrew/cask` entry waits on notarization and notability.
