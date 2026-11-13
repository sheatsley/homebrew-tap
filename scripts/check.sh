#!/usr/bin/env bash
#
# This script runs the checks that Homebrew's own CI (brew test-bot) runs on a
# tap, but locally, on this Mac, against the working tree of this repository.
# It is what `make check` (and the pre-push hook) call, and what Stagehand's
# release script calls before it pushes a new cask or formula. Nothing here
# needs GitHub Actions.
#
# By default it runs, for every formula and cask in the tap:
#
#     1. brew style      RuboCop with Homebrew's rules (formatting, stanza order),
#                        on Formula/ and Casks/ only; this repo's own shell
#                        scripts follow their author's style, not Homebrew's
#     2. brew readall    every file loads without errors
#     3. brew audit      --strict --online (URLs resolve, checksums, metadata)
#     4. brew livecheck  new versions can be detected (required upstream)
#
# Optional modes:
#
#     --new      also run `brew audit --new`, the stricter audit that reviewers
#                run on a pull request to Homebrew/homebrew-cask or
#                Homebrew/homebrew-core. Failures are reported but do not fail
#                the script, since some (signing, notability) are expected for
#                now; the output is the to-do list for an upstream submission.
#     --install  also install each formula from source and run its test, and
#                install each cask, then uninstall them. Packages that are
#                already installed are skipped so your own setup is untouched.
#
# brew audit only accepts tapped packages (not file paths), so if this checkout
# is not the one Homebrew tapped, it is linked into Homebrew's taps under a
# temporary name for the duration of the run and unlinked afterwards.
#
# Homebrew 6 ignores taps that have not been trusted (`brew trust`), so the tap
# being checked is trusted first. For Homebrew's own clone that trust is kept
# (it is your tap; the bootstrap's Brewfile declares the same trust); for the
# temporary link it is removed again afterwards.
#
# usage: scripts/check.sh [--new] [--install]
set -euo pipefail

USER_NAME="sheatsley"

log() {
  # This function prints a highlighted heading for the step that is starting.
  #
  # :param $*: the text to print
  # :return: None
  printf '==> %s\n' "$*"
}

die() {
  # This function prints an error message to stderr and exits.
  #
  # :param $*: the message to print
  # :return: does not return (exits with status 1)
  echo "check: $*" >&2
  exit 1
}

tap_name_for() {
  # This function works out the Homebrew name (user/name) of a tap directory if
  # Homebrew has tapped exactly that directory, by stripping Homebrew's Taps
  # prefix and the homebrew- part of the repository name.
  #
  # :param $1: the absolute, symlink-free path of the checkout
  # :return: prints user/name, or nothing if the directory is not tapped
  local path="$1" root
  root="$(cd "$(brew --repository)/Library/Taps" 2>/dev/null && pwd -P)" || return 0
  case "$path" in
    "$root"/*/homebrew-*)
      path="${path#"$root"/}"
      echo "${path%%/*}/${path#*/homebrew-}"
      ;;
  esac
}

packages() {
  # This function lists the formulae or casks in this checkout by file name.
  #
  # :param $1: the directory to list (Formula or Casks)
  # :return: prints one package name per line
  local file
  for file in "$REPO/$1"/*.rb; do
    [[ -e "$file" ]] || continue
    basename "$file" .rb
  done
}

main() {
  # This function parses the options, makes sure this checkout is tapped, and
  # runs the checks, stopping at the first failure (except in --new mode).
  #
  # :param $@: the command line options
  # :return: None (exits non-zero if a required check fails)
  local new=0 install=0 opt link="" formulae casks name status=0

  # parse the options
  for opt in "$@"; do
    case "$opt" in
      --new) new=1 ;;
      --install) install=1 ;;
      -h|--help) sed -n '2,/^set -euo/p' "$0" | sed -e '$d' -e 's/^# \{0,1\}//'; exit 0 ;;
      *) die "unknown option '$opt' (see --help)" ;;
    esac
  done
  command -v brew >/dev/null || die "Homebrew is not installed"
  export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 HOMEBREW_NO_ENV_HINTS=1

  # find this checkout, and its tap name if Homebrew tapped it directly
  REPO="$(cd "$(dirname "$0")/.." && pwd -P)"
  TAP="$(tap_name_for "$REPO")"

  # otherwise link it into Homebrew's taps under a temporary name
  if [[ -z "$TAP" ]]; then
    TAP="$USER_NAME/check-$$"
    link="$(brew --repository)/Library/Taps/$USER_NAME/homebrew-check-$$"
    mkdir -p "$(dirname "$link")"
    ln -s "$REPO" "$link"
    # shellcheck disable=SC2064  # expand $link and $TAP now; they are local to main
    trap "brew untrust --tap '$TAP' >/dev/null 2>&1 || true; rm -f '$link'" EXIT
  fi

  # trust the tap so Homebrew 6 loads its formulae and casks
  brew trust --tap "$TAP" >/dev/null
  log "Checking $REPO as $TAP"
  formulae="$(packages Formula)"
  casks="$(packages Casks)"
  if [[ -z "$formulae$casks" ]]; then
    log "No formulae or casks yet; nothing to check"
    return 0
  fi

  # style, loading, audit, and livecheck for the whole tap
  log "brew style"
  brew style "$REPO/Formula" "$REPO/Casks"
  log "brew readall"
  brew readall --os=all --arch=all "$TAP"
  log "brew audit --strict --online"
  brew audit --strict --online --tap="$TAP"
  log "brew livecheck"
  for name in $formulae; do
    brew livecheck --formula "$TAP/$name"
  done
  for name in $casks; do
    brew livecheck --cask "$TAP/$name"
  done

  # the stricter audit used for new upstream submissions (advisory)
  if (( new )); then
    for name in $formulae; do
      log "brew audit --new --formula $name (advisory)"
      brew audit --new --strict --online --formula "$TAP/$name" || status=1
    done
    for name in $casks; do
      log "brew audit --new --cask $name (advisory)"
      brew audit --new --strict --online --cask "$TAP/$name" || status=1
    done
    if (( status )); then
      log "The --new audit found problems (listed above) that would block an upstream submission"
    fi
  fi

  # install, test, and uninstall each package that is not already installed
  if (( install )); then
    for name in $formulae; do
      if brew list --formula "$name" &>/dev/null; then
        log "Skipping install test of formula $name (already installed)"
        continue
      fi
      log "Installing formula $name from source, testing, uninstalling"
      brew install --build-from-source "$TAP/$name"
      brew test "$TAP/$name"
      brew uninstall --formula "$TAP/$name"
    done
    for name in $casks; do
      if brew list --cask "$name" &>/dev/null; then
        log "Skipping install test of cask $name (already installed)"
        continue
      fi
      log "Installing cask $name, uninstalling"
      brew install --cask "$TAP/$name"
      brew uninstall --cask "$TAP/$name"
    done
  fi
  log "All checks passed"
}

main "$@"
