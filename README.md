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
| `setup_linux.sh` | Debian/Ubuntu only. Builds a metapackage from `linux/packages/kali-deb.ctl` and installs it, which pulls in the packages the dotfiles need (zsh included). |
| `setup_mac.sh` | Installs what `mac/packages/Brewfile` lists. Needs Homebrew. |
| `setup_common.sh` | Clones zplug into `~/.zplug`, creates the symlinks (`setup_links.sh`) and installs the zplug plugins. |

`setup.sh` picks the Linux or Mac script from the OS, then runs the common one.

It does not change your login shell. To switch to zsh:
```shell
sudo chsh -s "$(command -v zsh)" "$USER"
```

To add a package on Linux, add it to the `Depends` line in `linux/packages/kali-deb.ctl` and run `setup.sh` again.
