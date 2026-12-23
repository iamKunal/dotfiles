#!/usr/bin/env bash
# Linux packages, in two parts:
#   1. apt: build a metapackage from each deb control file and install them,
#      which pulls in everything they depend on. Microsoft's and Google's apt
#      repositories are added first, for the cloud tools.
#   2. Homebrew: install it if needed, then install what the Brewfile lists.
# Debian/Ubuntu only.

set -euo pipefail

ZFILES_HOME="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES_DIR="$ZFILES_HOME/linux/packages"
# One metapackage per control file.
DEB_CTLS=(
  "$PACKAGES_DIR/kali-deb.ctl"                  # what the dotfiles need
  "$PACKAGES_DIR/assaxor-dev-dependencies.ctl"  # libraries for building software
)
# Needs the vendor apt repositories below; left out if they cannot be added.
CLOUD_CTL="$PACKAGES_DIR/assaxor-cloud-clis.ctl"   # az, gcloud
APT_KEYRINGS=/etc/apt/keyrings
BREWFILE="$PACKAGES_DIR/Brewfile"
# Homebrew's standard Linux location; .myzshrc.before looks for it here.
BREW_PREFIX=/home/linuxbrew/.linuxbrew

step() { printf '\n==> %s\n' "$*"; }

if ! command -v apt-get >/dev/null; then
  echo 'error: setup_linux.sh needs apt (Debian/Ubuntu)' >&2
  exit 1
fi

# add_apt_repo NAME KEY_URL REPO_URL SUITE
# Adds a vendor apt repository, trusted only for its own signing key.
# Fails without changing anything if the repository has no such suite.
add_apt_repo() {
  local name="$1" key_url="$2" repo_url="$3" suite="$4"
  local key="$APT_KEYRINGS/$name.asc"
  local source="deb [arch=$(dpkg --print-architecture) signed-by=$key] $repo_url $suite main"

  if ! curl -fsSLo /dev/null "$repo_url/dists/$suite/Release"; then
    echo "warning: $repo_url has nothing for '$suite'" >&2
    return 1
  fi
  if [[ ! -s "$key" ]]; then
    sudo install -d -m 755 "$APT_KEYRINGS"
    curl -fsSL "$key_url" | sudo tee "$key" >/dev/null
    sudo chmod 644 "$key"
  fi
  echo "$source" | sudo tee "/etc/apt/sources.list.d/$name.list" >/dev/null
  echo "$name: $repo_url $suite"
}

step 'Adding the apt repositories for az and gcloud'
command -v curl >/dev/null || { sudo apt-get update; sudo apt-get install -y curl ca-certificates; }
codename="$(. /etc/os-release && echo "${VERSION_CODENAME:-}")"
if add_apt_repo azure-cli https://packages.microsoft.com/keys/microsoft.asc \
     https://packages.microsoft.com/repos/azure-cli "$codename" &&
   add_apt_repo google-cloud-sdk https://packages.cloud.google.com/apt/doc/apt-key.gpg \
     https://packages.cloud.google.com/apt cloud-sdk; then
  DEB_CTLS+=("$CLOUD_CTL")
else
  echo 'warning: skipping az and gcloud' >&2
fi

step 'Building the metapackages'
build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT
# apt reads the debs as its own unprivileged user.
chmod 755 "$build_dir"

# A deb is a folder with DEBIAN/control in it; these have nothing else.
debs=()
for ctl in "${DEB_CTLS[@]}"; do
  package="$(sed -n 's/^Package: *//p' "$ctl")"
  mkdir -p "$build_dir/$package/DEBIAN"
  cp "$ctl" "$build_dir/$package/DEBIAN/control"
  dpkg-deb --build --root-owner-group "$build_dir/$package" "$build_dir/$package.deb"
  debs+=("$build_dir/$package.deb")
done

step 'Installing the metapackages and their dependencies'
sudo apt-get update
sudo apt-get install -y "${debs[@]}"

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
