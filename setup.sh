#!/usr/bin/env bash
# Bootstrap a new machine: install packages for this OS, then link the
# dotfiles and set up zplug. Safe to run again.
#
# Written in bash because zsh may not be installed yet.

set -euo pipefail

ZFILES_HOME="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# AGENT_MODE_USER=1 marks an account that coding agents run as. It has no
# sudo and does not own Homebrew, so it skips the packages and uses what the
# main user installed. See .myzshrc.before for what else it changes.
if [[ "${AGENT_MODE_USER:-}" == 1 ]]; then
  printf '\n==> Agent mode: skipping packages\n'
else
  case "$(uname)" in
    Linux)  "$ZFILES_HOME/setup_linux.sh" ;;
    Darwin) "$ZFILES_HOME/setup_mac.sh" ;;
    *)
      echo "error: unsupported OS: $(uname)" >&2
      exit 1
      ;;
  esac
fi

"$ZFILES_HOME/setup_common.sh"
