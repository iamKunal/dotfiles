#!/usr/bin/env bash
# The steps every OS shares: clone zplug, link the dotfiles, install the
# zplug plugins. Expects zsh and git to be installed already.

set -euo pipefail

ZFILES_HOME="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# .zplugrc sources ~/.zplug/init.zsh, so zplug has to live there.
ZPLUG_HOME="$HOME/.zplug"

step() { printf '\n==> %s\n' "$*"; }

if [[ "$ZFILES_HOME" != "$HOME/.zfiles" ]]; then
  echo "warning: .zshrc expects this repo at ~/.zfiles, but it is at $ZFILES_HOME" >&2
fi

if ! command -v zsh >/dev/null; then
  echo 'error: zsh is not installed' >&2
  exit 1
fi

step 'Installing zplug'
if [[ -f "$ZPLUG_HOME/init.zsh" ]]; then
  echo "already in $ZPLUG_HOME"
else
  git clone --depth 1 https://github.com/zplug/zplug "$ZPLUG_HOME"
fi

step 'Linking dotfiles'
zsh "$ZFILES_HOME/setup_links.sh"

# .zplugrc declares the plugins; install whichever are not there yet.
# "zplug install" can exit non-zero after a clean install (no terminal), so
# check again afterwards instead of trusting its exit code.
step 'Installing zplug plugins'
ZFILES_HOME="$ZFILES_HOME" ZPLUG_HOME="$ZPLUG_HOME" zsh -c '
  source "$ZFILES_HOME/.myzshrc.before"
  source "$ZFILES_HOME/.zplugrc" >/dev/null 2>&1
  zplug check || { zplug install; zplug check; }
' || echo 'warning: some plugins did not install; open zsh and run "zplug install" to see why' >&2

# The login shell is left to you. An agent account cannot change its own.
zsh_path="$(command -v zsh)"
if [[ "${AGENT_MODE_USER:-}" != 1 && "${SHELL:-}" != "$zsh_path" ]]; then
  step 'zsh is not your login shell yet. To switch:'
  echo "  sudo chsh -s $zsh_path $USER"
fi

step 'Done'
