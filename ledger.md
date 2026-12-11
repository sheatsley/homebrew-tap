# homebrew-tap ledger

Open items and decisions for `sheatsley/tap`. Keep in sync with the Stagehand project ledger.

## Waiting on Ryan

None.

## Done

- Stagehand 0.3.0 (2026-12-10) removed `Formula/stagehand.rb`; the tap has its cask only.

## Decisions

- Stagehand is cask only (2026-12-10). Its formula passed `brew audit` but could never go upstream, since Stagehand ships a prebuilt app. No `tap_migrations.json` entry for formula users; Ryan sees no users beyond himself.
- gtok's formula (build from source, added in PR 2 at v0.1.0) is published by gtok's `scripts/update-tap.sh` from its `packaging/homebrew/gtok.rb`; gtok keeps this tap's README and CLAUDE.md current for it.
- ledgerdemain's formula (build from source, first published at v0.1.0 on 2026-12-11) works the same way, from its `packaging/homebrew/ledgerdemain.rb` and `scripts/update-tap.sh`. It has a `service` block (`ledgerdemain watch`), so `brew services start ledgerdemain` runs it in the background.
- Casks and formulas are generated from each app repo's `packaging/homebrew/` by its `scripts/update-tap.sh`; never edited here by hand or through GitHub's web UI.
- Commits on `main` are signed by Ryan's key. Cloud sessions draft PRs and Ryan merges them with `prmerge`.
- Checks run locally with `make check`; no GitHub Actions.
- Apple Developer account is deferred, so packages stay ad-hoc signed and an official `homebrew/cask` entry waits on notarization and notability.
