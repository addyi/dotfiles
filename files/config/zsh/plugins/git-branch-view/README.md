# Git Branch View (`git-branch-view`)

A high-density, tabular Git branch overview plugin for Oh-My-Zsh designed to eliminate visual jitter and minimize cognitive overhead during branch triaging.

---

## Overview & Value Proposition

Standard `git branch -v` / `git branch -vv` output suffers from variable field lengths, ragged column alignments, and redundant noise. `git-branch-view` replaces this with a strictly aligned, color-coded, and prioritized branch table.

### Key Features

- **Strict Tabular Alignment**: Dynamic column padding eliminates horizontal shifting across branches, timestamps, and commit subjects.
- **Instant HEAD Recognition**: The active working branch is highlighted in bold with a prominent `➜` indicator.
- **Linked Worktree Awareness**: Branches actively checked out in secondary worktrees are clearly designated with a `◆` diamond symbol.
- **Compact Upstream Status**: Fast visual indicators replace verbose tracking branches:
  - `●` (Green): Upstream tracked and in sync.
  - `● [ahead N, behind M]` (Green + Red): Upstream tracked with divergence counts.
  - `○` (Dim): Local branch without configured upstream.
  - `✗` (Red): Upstream branch has been deleted or gone on remote.
- **Relative Recency Timestamps**: Quick temporal context (`X minutes ago`, `X days ago`) for rapid branch grooming.
- **Line Discipline & Truncation**: Branch names exceeding 40 characters and commit subjects exceeding 80 characters are cleanly ellipsised (`…`) to preserve strict column geometry and prevent terminal wrapping.

---

## Aliases

| Alias  | Description             | mnemonic           | Sort Order                                   |
|:-------|:------------------------|:-------------------|:---------------------------------------------|
| `gbv`  | Tabular branch overview | git branch verbose | Sorted by commit recency (most recent first) |
| `gbva` | Tabular branch overview | ... alphabetically | Sorted alphabetically by branch name         |

---

## Visual Format

```text
➜ claude   12 minutes ago  ●           Update git branch view plugin
  main     2 days ago      ●           Initial base commit
◆ feat/ui  3 days ago      ● [ahead 1] Implement new dashboard component
  fix/bug  5 days ago      ○           Temporary local debug branch
  old/wip  2 weeks ago     ✗           Obsolete remote feature
```

### Legend

- `➜` (Green, Bold): Active `HEAD` branch.
- `◆` (Cyan): Branch checked out in another linked Git worktree.
- `●` (Green): Upstream tracked.
- `○` (Dim): Untracked local branch.
- `✗` (Red): Upstream deleted (`[gone]`).
