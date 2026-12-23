# vim: filetype=zsh:
# Read by every zsh, before anything else.
#
# zsh does not read ~/.profile, which is where the OS and tools that only know
# sh/bash put this account's PATH and other environment. Load it once: the
# guard is exported, so shells started from this one skip it.
# Ubuntu's /etc/zsh/zshrc runs compinit before ~/.zshrc gets a say. Skip it:
# .zshrc runs its own, after dropping completion folders zsh would not trust.
skip_global_compinit=1

if [[ -z "${ZFILES_PROFILE_LOADED:-}" && -r "$HOME/.profile" ]]; then
  export ZFILES_PROFILE_LOADED=1
  emulate sh -c '. "$HOME/.profile"'
  # ~/.profile may add folders that are already there, e.g. when zsh is
  # started from a bash login shell that has read it too.
  typeset -U path
fi

# Agent accounts have no browser. Set here, not in .zshrc, so that the
# non-interactive shells agents run commands in get it too. Same test as
# isAgent, which is only defined for interactive shells.
if [[ "${AGENT_MODE_USER:-}" == 1 ]]; then
  export CLICKGRESCTL_HEADLESS_LOGIN=1
fi
