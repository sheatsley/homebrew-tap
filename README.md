# sheatsley/tap

A [Homebrew](https://brew.sh) tap for software by Ryan Sheatsley. Everything here targets Macs with Apple silicon.

## Install

Install packages by their full name. This taps the repository and trusts only that package:

```sh
brew install --cask sheatsley/tap/stagehand
brew install sheatsley/tap/gtok
brew install sheatsley/tap/ledgerdemain
```

Homebrew 6 and later ignore packages from taps you haven't trusted. To use short names (`brew install --cask stagehand`), trust the whole tap once:

```sh
brew tap sheatsley/tap
brew trust sheatsley/tap
```

In a Brewfile, declare the trust on the tap so `brew bundle cleanup` keeps it:

```ruby
tap "sheatsley/tap", trusted: true
cask "sheatsley/tap/stagehand"
brew "sheatsley/tap/gtok"
brew "sheatsley/tap/ledgerdemain"
```

## Packages

| Package | Type | Description |
| --- | --- | --- |
| [Stagehand](https://github.com/sheatsley/stagehand) | cask | Menu bar app that reconnects Sidecar and restores Stage Manager stages |
| [gtok](https://github.com/sheatsley/gtok) | formula | Command-line tool that injects GPG-encrypted Keychain tokens into a single command |
| [ledgerdemain](https://github.com/sheatsley/ledgerdemain) | formula | Command-line tool and background service that syncs the items waiting on you in project ledgers to Reminders |

Packages come in two forms:

- **Cask** (`brew install --cask <name>`): installs the prebuilt app attached to the project's GitHub release.
- **Formula** (`brew install <name>`): builds the tool from the release's source code on your Mac. This needs the Xcode Command Line Tools.

The prebuilt apps are not notarized by Apple, so macOS blocks them the first time they open. To allow one, go to **System Settings → Privacy & Security** and click **Open Anyway**.

## Verifying

Every commit in this tap is signed with key `D4FA4A5C5DA6CCB90433D9921A2405C9E6BFBE34` ([public key](https://sheatsley.me/public.asc)). Each cask and formula pins the SHA-256 of what it downloads, so a good signature on `HEAD` also covers the downloaded apps and source code. To check it yourself:

```sh
git -C "$(brew --repository sheatsley/tap)" verify-commit HEAD
```

## Maintaining

Each project publishes its own releases and updates its cask or formula here. Stagehand's `make release` and the `scripts/update-tap.sh` of gtok and ledgerdemain, for example, commit and push the new version to this tap after the checks below pass.

Checks run locally instead of on GitHub Actions. They're the same `brew` commands that Homebrew's CI runs:

```sh
make check          # brew style, readall, audit --strict --online, livecheck
make check-new      # also the stricter audit used for submissions to Homebrew itself
make check-install  # also install, test, and uninstall each package
make hooks          # run `make check` and require signed commits before every push
```

## License

[BSD 2-Clause](LICENSE), the same license Homebrew uses. The license covers the formula and cask definitions in this repository. Each package has its own license.
