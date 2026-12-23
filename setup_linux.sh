#!/usr/bin/env bash
# Linux packages, in two parts:
#   1. apt: build the dotfiles metapackage from the deb control file and
#      install it, which pulls in everything it depends on.
#   2. Homebrew: install it if needed, then install what the Brewfile lists.
# Debian/Ubuntu only.

set -euo pipefail

ZFILES_HOME="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEB_CTL="$ZFILES_HOME/linux/packages/kali-deb.ctl"
BREWFILE="$ZFILES_HOME/linux/packages/Brewfile"
# Homebrew's standard Linux location; .myzshrc.before looks for it here.
BREW_PREFIX=/home/linuxbrew/.linuxbrew

step() { printf '\n==> %s\n' "$*"; }

if ! command -v apt-get >/dev/null; then
  echo 'error: setup_linux.sh needs apt (Debian/Ubuntu)' >&2
  exit 1
fi

step 'Building the dotfiles metapackage'
package="$(sed -n 's/^Package: *//p' "$DEB_CTL")"
build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT
# apt reads the deb as its own unprivileged user.
chmod 755 "$build_dir"

# A deb is a folder with DEBIAN/control in it; this one has nothing else.
mkdir -p "$build_dir/pkg/DEBIAN"
cp "$DEB_CTL" "$build_dir/pkg/DEBIAN/control"
deb="$build_dir/$package.deb"
dpkg-deb --build --root-owner-group "$build_dir/pkg" "$deb"

step "Installing $package and its dependencies"
sudo apt-get update
sudo apt-get install -y "$deb"

step 'Installing Homebrew'
if [[ -x "$BREW_PREFIX/bin/brew" ]]; then
  echo "already in $BREW_PREFIX"
else
  # Homebrew's installer wants sudo to create its folder. Creating it here,
  # owned by you, lets the installer run without it.
  sudo mkdir -p "$BREW_PREFIX"
  sudo chown "$(id -un):$(id -gn)" "$BREW_PREFIX"
  NONINTERACTIVE=1 bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

step 'Installing Homebrew packages'
# Install what is missing; leave what is already installed at its version.
"$BREW_PREFIX/bin/brew" bundle install --no-upgrade --file "$BREWFILE" ||
  echo 'warning: some Homebrew packages did not install; see above' >&2
