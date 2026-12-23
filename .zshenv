# vim: filetype=zsh:
# Read by every zsh, before anything else.
#
# zsh does not read ~/.profile, which is where the OS and tools that only know
# sh/bash put this account's PATH and other environment. Load it once: the
# guard is exported, so shells started from this one skip it.
if [[ -z "${ZFILES_PROFILE_LOADED:-}" && -r "$HOME/.profile" ]]; then
  export ZFILES_PROFILE_LOADED=1
  emulate sh -c '. "$HOME/.profile"'
  # ~/.profile may add folders that are already there, e.g. when zsh is
  # started from a bash login shell that has read it too.
  typeset -U path
fi
