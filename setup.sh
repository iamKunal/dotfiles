#!/usr/bin/env bash
# Bootstrap a new machine: install packages for this OS, then link the
# dotfiles and set up zplug. Safe to run again.
#
# Written in bash because zsh may not be installed yet.

set -euo pipefail

ZFILES_HOME="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

case "$(uname)" in
  Linux)  "$ZFILES_HOME/setup_linux.sh" ;;
  Darwin) "$ZFILES_HOME/setup_mac.sh" ;;
  *)
    echo "error: unsupported OS: $(uname)" >&2
    exit 1
    ;;
esac

"$ZFILES_HOME/setup_common.sh"
