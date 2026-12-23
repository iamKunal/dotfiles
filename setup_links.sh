#!/usr/bin/env zsh

set -x

REAL_DIR=$(dirname -- "$0:A")

# src or src:dst (when target name differs).
# src is relative to .zfiles, dst is relative to $HOME.
LINKS=(
  .zshenv
  .zshrc
  .vimrc.before
  .vimrc.after
)

# An agent account (AGENT_MODE_USER=1) keeps its own git config and has no
# use for mackup.
if [[ "${AGENT_MODE_USER:-}" != 1 ]]; then
  LINKS+=(
    .mackup.cfg
    .mackup
    git:.config/git
  )
fi

for entry in $LINKS; do
  src=${entry%%:*}
  dst=${entry##*:}
  target=$HOME/$dst
  mkdir -p "$(dirname -- "$target")"
  ln -sfn "$REAL_DIR/$src" "$target"
done
