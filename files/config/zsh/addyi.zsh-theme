# ------------------------------------------------------------------------------
# Addyi Zsh Theme (`addyi.zsh-theme`)
#
# Lightweight, resilient prompt based on robbyrussell with WIP commit detection
# and high-performance git status integration.
#
# Features:
#   - Return status: Green/Red arrow (➜) with %1{...%} multibyte width wrapping
#     to prevent cursor drift and terminal redraw glitching
#   - SSH / Root context: Displays user@host in remote sessions, '#' for root
#   - Current directory: Cyan colored path with full ~ substitution (%~)
#   - Git super status: Rich repository state via git-prompt plugin
#   - WIP indicator: Highlights WIP commits ([WIP!!])
#   - Defensive fallback: Gracefully falls back to standard git_prompt_info if
#     git-prompt is unavailable
#
# Influenced by:
#   - robbyrussell.zsh-theme
#   - https://github.com/ecbrodie/robbyrussell-WIP-theme/
# ------------------------------------------------------------------------------

# Fast WIP detection using pure Zsh string matching (avoids external grep subshell forks)
work_in_progress() {
  local last_subject
  last_subject=$(git log -n 1 --format="%s" 2>/dev/null) || return
  if [[ "$last_subject" == *"--wip--"* ]]; then
    print -n " %{$fg[red]%}[WIP!!]%{$reset_color%}"
  fi
}

# Safe wrapper for git status
# Note: git_super_status is provided by the git-prompt plugin
_addyi_git_status() {
  if (( $+functions[git_super_status] )); then
    local status_output
    status_output=$(git_super_status)
    if [[ -n "$status_output" ]]; then
      print -n " ${status_output}$(work_in_progress)%{$reset_color%}"
    fi
  elif (( $+functions[git_prompt_info] )); then
    print -n " $(git_prompt_info)"
  fi
}

# SSH and root session context indicator
ssh_info=""
if [[ -n "$SSH_CONNECTION" || -n "$SSH_TTY" ]]; then
  ssh_info="%{$fg[yellow]%}%n@%m:%{$reset_color%} "
fi
root_info="%(#.%{$fg_bold[red]%}# .)"

# Status symbol: wrapped %1{➜%} prevents terminal line-redraw glitching and cursor drift
return_status="%(?:%{$fg_bold[green]%}%1{➜%} :%{$fg_bold[red]%}%1{➜%} )%{$reset_color%}"

# Folder of current directory (%~ preserves full path with ~ substitution)
directory="%{$fg[cyan]%}%~%{$reset_color%}"

# Assemble prompt
PROMPT="${ssh_info}${root_info}${return_status}${directory}\$(_addyi_git_status) "
RPROMPT='' # remove right prompt of git-prompt plugin
