# Dotfiles Backup

This backup was created by the dotfiles setup from <https://github.com/addyi/dotfiles>. On its first run, before
changing anything, the setup copied every file it was about to touch into `~/.config/backup/`:

- Files the setup **overwrites** with its own version (shell, git, ssh, editor and terminal configs).
- Files that **conflict** with the setup, e.g. `~/.zprofile` or `~/.gitconfig`. They are **deleted** after the backup.

The backup is made only once. As long as `~/.config/backup/manifest.yml` exists, later runs of the setup leave this
directory alone. Which files are covered is defined in `roles/base/defaults/main.yml` of the repository.

## Layout

```text
~/.config/backup/
├── README.md       this file
├── manifest.yml    what was found before the setup ran
└── home/           the backed-up files, with the same paths as in $HOME
```

`manifest.yml` lists paths relative to `$HOME`:

```yaml
created: '2026-12-03T12:07:31Z'
login_shell: /bin/zsh
backed_up_and_replaced:  # in home/, overwritten by the setup
- .zshrc
backed_up_and_deleted:   # in home/, deleted by the setup
- .zprofile
not_present_before:      # created by the setup, nothing to restore
- .bashrc
```

## Restoring by hand

Restore a single file (use the same relative path on both sides):

```bash
cp -a ~/.config/backup/home/.ssh/config ~/.ssh/config
```

Or restore all backed-up files at once (overwrites the current versions):

```bash
cp -a ~/.config/backup/home/. ~/
```

This does not remove anything the setup added: files under `not_present_before`, oh-my-zsh in `~/.config/zsh`, and
installed packages stay in place. Remove them manually if needed. To get the original login shell back, run
`chsh -s <login_shell from manifest.yml>`.

`~/.zshrc.local` and `~/.config/shell/env.local.sh` hold machine-specific settings and are only loaded by the setup's
configs. After restoring your own shell configs, nothing loads them anymore: move what you still need into your own
configuration files.
