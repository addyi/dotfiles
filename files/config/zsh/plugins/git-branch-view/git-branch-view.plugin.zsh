# ------------------------------------------------------------------------------
# Git Branch View Oh-My-Zsh Plugin (`git-branch-view`)
#
# High-density, tabular Git branch overview optimized for speed, visual clarity,
# and cognitive efficiency. Eliminates horizontal jitter and replaces verbose
# output with concise indicators and dynamic column padding.
#
# Features:
#   - Dynamic column alignment across branches, dates, upstream, and subjects
#   - HEAD row highlighting: Bold text with green arrow (➜)
#   - Linked worktree indicator: Cyan diamond (◆) for checkouts in other worktrees
#   - Compact upstream status:
#       ●                   Tracked and in sync
#       ● [ahead N, behind] Tracked with local divergence
#       ○                   Untracked local branch
#       ✗                   Upstream branch deleted / gone on remote
#   - Line discipline: Branch names (40 chars) and subjects (80 chars) ellipsised (… )
#
# Aliases:
#   gbv  - Overview sorted by commit recency (--sort=-committerdate)
#   gbva - Overview sorted alphabetically (--sort=refname)
# ------------------------------------------------------------------------------

_git_branch_table() {
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git branch "$@"
    return $?
  fi

  local default_sort="--sort=-committerdate"
  local -a args=()
  local has_sort=0

  for arg in "$@"; do
    if [[ "$arg" == --sort=* ]] || [[ "$arg" == --sort ]]; then
      has_sort=1
    fi
    args+=("$arg")
  done

  if (( ! has_sort )); then
    args=("$default_sort" "${args[@]}")
  fi

  git branch "${args[@]}" --format='%(HEAD)%09%(refname)%09%(refname:short)%09%(committerdate:relative)%09%(upstream)%09%(upstream:track)%09%(contents:subject)%09%(worktreepath)' | \
  awk -F'\t' -v root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)" '
  BEGIN {
    c_reset      = "\033[0m"
    c_bold       = "\033[1m"
    c_green      = "\033[32m"
    c_green_bold = "\033[1;32m"
    c_yellow     = "\033[33m"
    c_red        = "\033[31m"
    c_red_bold   = "\033[1;31m"
    c_cyan       = "\033[36m"
    c_dim        = "\033[90m"

    UP_NONE   = 0
    UP_EXISTS = 1
    UP_GONE   = 2
    UP_REMOTE = 3
  }
  function pad(s, len) {
    res = s
    while (length(res) < len) res = res " "
    return res
  }
  {
    n++
    head[n]      = $1
    refname[n]   = $2
    bname        = $3
    if (length(bname) > 40) {
      bname = substr(bname, 1, 39) "…"
      b_vis = 40
    } else {
      b_vis = length(bname)
    }
    shortname[n]       = bname
    branch_vis_len[n]  = b_vis

    date[n]      = $4
    upstream[n]  = $5
    uptrack[n]   = $6
    subj         = $7
    if (length(subj) > 80) {
      subj = substr(subj, 1, 79) "…"
      s_vis = 80
    } else {
      s_vis = length(subj)
    }
    subject[n]         = subj
    subject_vis_len[n] = s_vis
    wt_raw[n]          = $8

    # Head / Worktree mark (1 = HEAD, 2 = Linked Worktree, 0 = regular)
    if (head[n] == "*") {
      mark[n] = 1
    } else if (wt_raw[n] != "" && wt_raw[n] != root) {
      mark[n] = 2
    } else {
      mark[n] = 0
    }

    branch_len = 2 + branch_vis_len[n]
    if (branch_len > max_branch) max_branch = branch_len

    if (length(date[n]) > max_date) max_date = length(date[n])

    # Upstream state
    if (refname[n] ~ /^refs\/remotes\//) {
      up_status[n]  = UP_REMOTE
      up_track[n]   = ""
      up_vis_len[n] = 0
    } else if (index(uptrack[n], "[gone]") > 0) {
      up_status[n]  = UP_GONE
      up_track[n]   = ""
      up_vis_len[n] = 1
    } else if (upstream[n] != "") {
      up_status[n] = UP_EXISTS
      track        = uptrack[n]
      up_track[n]  = track
      if (track != "") {
        up_vis_len[n] = 2 + length(track)
      } else {
        up_vis_len[n] = 1
      }
    } else {
      up_status[n]  = UP_NONE
      up_track[n]   = ""
      up_vis_len[n] = 1
    }

    if (up_vis_len[n] > max_upstream) max_upstream = up_vis_len[n]
    if (subject_vis_len[n] > max_subject) max_subject = subject_vis_len[n]
  }
  END {
    for (i = 1; i <= n; i++) {
      is_head = (mark[i] == 1)

      # Mark & Branch column
      if (is_head) {
        m_char = c_green_bold "➜" c_reset
        b_char = c_green_bold shortname[i] c_reset
      } else if (mark[i] == 2) {
        m_char = c_cyan "◆" c_reset
        b_char = c_cyan shortname[i] c_reset
      } else {
        m_char = " "
        if (refname[i] ~ /^refs\/remotes\//) {
          b_char = c_red shortname[i] c_reset
        } else {
          b_char = c_yellow shortname[i] c_reset
        }
      }
      b_pad = pad("", max_branch - (2 + branch_vis_len[i]))

      # Committer Date
      if (is_head) {
        d_col = c_green_bold date[i] c_reset
      } else {
        d_col = c_green date[i] c_reset
      }
      d_pad = pad("", max_date - length(date[i]))

      # Upstream
      if (up_status[i] == UP_GONE) {
        u_col = (is_head ? c_red_bold : c_red) "✗" c_reset
      } else if (up_status[i] == UP_EXISTS) {
        u_col = (is_head ? c_green_bold : c_green) "●" c_reset
        if (up_track[i] != "") {
          u_col = u_col " " (is_head ? c_red_bold : c_red) up_track[i] c_reset
        }
      } else if (up_status[i] == UP_NONE) {
        u_col = (is_head ? c_bold c_dim : c_dim) "○" c_reset
      } else {
        u_col = ""
      }
      u_pad = pad("", max_upstream - up_vis_len[i])

      # Subject
      if (is_head) {
        s_col = c_bold subject[i] c_reset
      } else {
        s_col = subject[i]
      }
      s_pad = pad("", max_subject - subject_vis_len[i])

      printf "%s %s%s  %s%s  %s%s  %s\n", m_char, b_char, b_pad, d_col, d_pad, u_col, u_pad, s_col
    }
  }'
}

alias gbv="_git_branch_table"
alias gbva="_git_branch_table --sort=refname"
