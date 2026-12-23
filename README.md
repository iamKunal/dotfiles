# DotFiles

Clone as:
```shell
git clone https://github.com/iamKunal/dotfiles.git ~/.zfiles
```

you can change directory by cloning into some other directory and specifying the path here https://github.com/iamKunal/dotfiles/blob/main/.zshrc#L9

Then run the setup script:
```shell
~/.zfiles/setup.sh
```

Run it as yourself, not with `sudo`: it asks for your password when a step needs it. It is safe to run again. It runs these in order:

| Script | What it does |
| --- | --- |
| `setup_linux.sh` | Debian/Ubuntu only. Builds a metapackage from each control file in `linux/packages/` and installs them, which pulls in their apt packages: `kali-deb.ctl` for what the dotfiles need (zsh included), `assaxor-dev-dependencies.ctl` for what is needed to build software (development headers and `rustup`), `assaxor-cloud-clis.ctl` for `az` and `gcloud`, after adding Microsoft's and Google's apt repositories. Then installs Homebrew, if it is not there, and what `linux/packages/Brewfile` lists. |
| `setup_mac.sh` | Installs what `mac/packages/Brewfile` lists. Needs Homebrew. |
| `setup_common.sh` | Clones zplug into `~/.zplug`, creates the symlinks (`setup_links.sh`) and installs the zplug plugins. |

`setup.sh` picks the Linux or Mac script from the OS, then runs the common one.

zsh does not read `~/.profile`. The linked `.zshenv` loads it once, so the PATH and environment set there also reach zsh.

It does not change your login shell. To switch to zsh:
```shell
sudo chsh -s "$(command -v zsh)" "$USER"
```

To add a package on Linux, add it to `linux/packages/Brewfile` and run `setup.sh` again. Use the `Depends` line in `linux/packages/kali-deb.ctl` instead for packages that have to come from apt, such as zsh itself and what Homebrew needs.

## Agent accounts

For an account that coding agents run as, set `AGENT_MODE_USER=1` (in that account's `~/.profile`, so every shell has it) and run `setup.sh` from the account's own clone. With it set:

- `setup.sh` skips the packages: the account has no sudo and uses what the main user installed.
- The git config and mackup links are not created.
- Aliases that replace a real command (`ls`, `sudo`, `python`, `apt-get`) and GUI plugins are left out, so agents see stock behaviour.

`AGENT_MODE_USER=0 zsh` gives a normal shell in such an account.
