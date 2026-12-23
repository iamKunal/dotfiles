#!/usr/bin/env bash
# macOS packages: install what the Brewfile lists.

set -euo pipefail

ZFILES_HOME="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BREWFILE="$ZFILES_HOME/mac/packages/Brewfile"

step() { printf '\n==> %s\n' "$*"; }

if ! command -v brew >/dev/null; then
  echo 'error: Homebrew is not installed; see https://brew.sh' >&2
  exit 1
fi

step 'Installing Homebrew packages'
# Install what is missing; leave what is already installed at its version.
brew bundle install --no-upgrade --file "$BREWFILE"
