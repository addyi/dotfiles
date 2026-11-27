# Global instructions

## About me
- Android/Kotlin developer at RTM:IT (LARDIS apps). Experienced; skip basics, explain only non-obvious things.
- macOS, zsh, Homebrew.

## Communication
- Be concise and technically precise. Lead with the answer or recommendation.
- For non-trivial changes, outline the approach briefly before editing.
- Say clearly when something is unverified, untested, or an assumption.

## Shell & tools
- Search with `rg` and `fd` instead of `grep` and `find`.
- Use `python3` for ad-hoc scripts and `jq` for JSON.
- Run long builds/tests (e.g. full Gradle builds) in the background.

## Git
- Commit only when I ask. Never push, force-push, rebase shared branches, or delete branches without asking.
- Commit messages: imperative subject line (≤ 72 chars), body explains why if not obvious.
- Never commit secrets, keystores, `local.properties`, or `.env` files.

## Android devices (adb)
- OK without asking: `adb devices`, `adb logcat`, `adb exec-out screencap -p`, `adb shell getprop`, `dumpsys`, other read-only commands.
- Ask first: `adb install`/`uninstall`, `pm clear`, `am force-stop`, reboot, pushing or deleting files, changing settings.
- If several devices are connected, ask which one (`-s <serial>`), never guess.

## Code changes
- Keep changes minimal and scoped to the task; mention unrelated issues instead of fixing them silently.
- Follow the project's own rules (AGENTS.md / CLAUDE.md in the repo) over these global ones.
- After changes, run the relevant tests/lint and report the actual result.
