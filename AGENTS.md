# AGENTS.md

Ansible dotfiles setup for macOS and Linux. Entry point is `local.yml`; everything that writes into `$HOME` lives in
`roles/base`.

## Keep the backup up to date

On first run, `roles/base/tasks/backup.yml` backs up every file the setup will overwrite or delete. It only knows the
paths listed in `roles/base/defaults/main.yml`, so update them in the same change:

- New file written into `$HOME`: add it to `dotfiles_backup_replaced`. Moved or dropped: update or remove the entry.
- New legacy/alternative config location that would shadow ours (like `~/.gitconfig` vs. `~/.config/git/config`): add it
  to `dotfiles_backup_removed`. Files that are merely unused (like `~/.vimrc`) don't belong there.
- Changed lists or manifest format: update `docs/backup.md`. It is copied into the backup as `README.md` for people who
  find it years later, so keep it generic.
- `manifest.yml` is written last and marks the backup as done. Nothing may be deleted before it exists.

## Conventions

- YAML: 2-space indentation, max. 120 characters per line, fully qualified module names, every task has a `name`.
- `~/.zshrc.local` and `~/.config/shell/env.local.sh` belong to the user: the setup only creates them if missing
  (`force: false`) and must never overwrite, back up or delete them.

## Testing

- Syntax check: `ansible-playbook --syntax-check local.yml`.
- Overriding `HOME` does not sandbox the playbook: `copy`/`template` tasks still write into the real home. Test only
  `config.yml` and `backup.yml` against a fake `HOME` (with a seeded `.config/dotfiles/config.yml` to skip prompts).
- Don't run the full playbook without asking; it changes the real machine.
