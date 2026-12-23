#!/usr/bin/env bash
# Linux packages: build the dotfiles metapackage from the deb control file
# and install it, which pulls in everything it depends on.
# Debian/Ubuntu only.

set -euo pipefail

ZFILES_HOME="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEB_CTL="$ZFILES_HOME/linux/packages/kali-deb.ctl"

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
