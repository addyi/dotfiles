# Welcome to my Dotfiles :wave:

Hey there! This repo is all about eliminating repetitive setup friction and maximizing daily developer happiness with minimal effort. Powered by **Ansible**, it transforms a fresh macOS or Linux machine into a fully equipped, cozy development environment in just a few minutes.

## What This Does

Instead of wasting valuable hours manually tweaking settings and copying files, this project automates the entire setup:

- 📦 **Installs Packages**: Automatically provisions essential CLI utilities, GUI apps, and development runtimes via Homebrew on macOS and native package managers on Linux (Arch, Fedora, Debian/Ubuntu).
- 🗂️ **Moves Config Files**: Puts configuration dotfiles right where they belong across your home directory (`~/.config`, `~/.zshrc`, `~/.gitconfig`, SSH configs, and more).
- 🛠️ **Sets Up Tools**: Wires up your daily workflow tools—including Zsh with Oh My Zsh, Tmux & TPM, Neovim, Micro, Ghostty, and Git—so you can hit the ground running with zero hassle.

## Quick Start (Installation)

Getting up and running takes just two quick steps:

### 1. Install Ansible

- **macOS** (via [Homebrew](https://brew.sh/)):
  ```bash
  brew install ansible
  ```
- **Linux** (using your distro's package manager):
  ```bash
  # Arch Linux
  sudo pacman -Syu ansible git

  # Fedora / RedHat
  sudo dnf install -y ansible git

  # Debian / Ubuntu
  sudo apt update && sudo apt install -y ansible git
  ```

### 2. Run `ansible-pull`

Let Ansible pull this repository and do the heavy lifting:

- **macOS**:
  ```bash
  ansible-pull -U https://github.com/addyi/dotfiles
  ```
- **Linux** (pass `-K` to prompt for sudo):
  ```bash
  ansible-pull -U https://github.com/addyi/dotfiles -K
  ```

## Configuration & Customization

When you run this playbook for the first time, an interactive onboarding prompt will ask for your personal preferences:
- **Git Name & Email**: Configures your identity in `~/.config/git/config`.
- **Default Editor**: Sets your preferred terminal editor (`nvim`, `micro`, `nano`, `vim`) across `$EDITOR`, Git, and shell configs.
- **Optional macOS GUI Apps**: Choose whether to install GUI applications (Ghostty, Rectangle, Itsycal, JetBrains Toolbox).
- **Claude Configuration**: Choose whether to set up global `CLAUDE.md` in `~/.claude/CLAUDE.md`.

Your choices are automatically saved to **`~/.config/dotfiles/config.yml`** so subsequent runs execute seamlessly without re-prompting.

### Customizing `config.yml`

You can edit `~/.config/dotfiles/config.yml` at any time to update your settings:

```yaml
---
git_user_name: "Adrian Renner (addyi)"
git_user_email: "addyi@users.noreply.github.com"
default_editor: "micro" # micro, nvim, nano
install_optional_apps: false # set to true to install optional GUI apps
install_claude_config: false # set to true to set up ~/.claude/CLAUDE.md
```

Any omitted values will safely fall back to the repository defaults.

## Local Customization

Shell configurations are managed by this repository and overwritten on every run:
- Put machine-specific environment variables and credentials into **`~/.config/shell/env.local.sh`** (loaded by all shells and non-interactive scripts).
- Put machine-specific interactive zsh settings (aliases, completions, plugin settings) into **`~/.zshrc.local`** (loaded at the end of `~/.zshrc`).

The setup creates these files with starter comments if missing and never overwrites them afterwards.

## Update Notifications

The setup never updates itself. Instead, zsh checks about once a week in the background whether `master` has a new
version and, if so, prints a one-line hint with the update command (at most once a week). To turn it off, add
`DOTFILES_UPDATE_CHECK=false` to `~/.zshrc.local`. Details are in
[`dotfiles-update.plugin.zsh`](files/config/zsh/plugins/dotfiles-update/dotfiles-update.plugin.zsh).

## Backup & Restore

On the first run, every file the setup overwrites or deletes (e.g. `~/.zshrc`, `~/.zprofile`, `~/.gitconfig`) is backed
up to `~/.config/backup/`. See [docs/backup.md](docs/backup.md) for what is backed up and how to restore it by hand.

---

> 💡 **Need more details or local testing instructions?** Check out the [`docs`](docs) folder and [docs/ansible.md](docs/ansible.md) for extra guides and tips!
