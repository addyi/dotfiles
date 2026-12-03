# ------------------------------------------------------------------------------
# dotfiles-update Oh-My-Zsh Plugin
# Tells you when the dotfiles repository has a new version on master. Never updates anything itself.
#
# - Runs once, right before the first prompt, so settings from ~/.zshrc.local apply and the message appears last.
# - It only checks file timestamps (zsh glob qualifiers) and reads small files: no network, no forks.
# - Once per interval, `git ls-remote` runs detached in the background and caches the master commit.
#   If it fails (offline), it is retried after a day; nothing is shown.
# - The message appears at most once per interval, even with many shells or tmux panes.
#
# Settings (e.g. in ~/.zshrc.local):
#   DOTFILES_UPDATE_CHECK=false          disable the check and the message
#   DOTFILES_UPDATE_INTERVAL_DAYS=7      days between checks and between messages
#   DOTFILES_UPDATE_REPO=<url>           repository to check (default: https://github.com/addyi/dotfiles)
# ------------------------------------------------------------------------------

autoload -Uz add-zsh-hook

_dotfiles_update_check() {
  add-zsh-hook -d precmd _dotfiles_update_check   # only once per shell
  [[ ${DOTFILES_UPDATE_CHECK:-true} == false ]] && return 0

  setopt localoptions extendedglob
  local repo=${DOTFILES_UPDATE_REPO:-https://github.com/addyi/dotfiles}
  local -i days=${DOTFILES_UPDATE_INTERVAL_DAYS:-7}
  (( days < 1 )) && days=1
  local installed_file=$HOME/.config/dotfiles/installed-commit
  local cache=${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles
  local remote_file=$cache/remote-commit   # master commit from the last successful check
  local checked=$cache/last-check          # touched after a successful check
  local failed=$cache/last-failure         # touched after a failed check
  local notified=$cache/last-notified      # touched when the message was shown

  # Not installed via the playbook (or installed before this plugin existed): nothing to compare.
  [[ -r $installed_file ]] || return 0

  # True if the file is missing or older than the given number of days. `m+N` means "more than N whole days".
  .dotfiles_update_due() { [[ ! -e $1 || -n $1(#qNm+$(( $2 - 1 ))) ]] }

  # Show the message if master moved away from the installed commit.
  if [[ -r $remote_file ]] && .dotfiles_update_due $notified $days; then
    local installed=$(<$installed_file) remote=$(<$remote_file)
    if [[ -n $remote && $remote != $installed ]]; then
      local cmd="ansible-pull -U $repo"
      [[ $OSTYPE == linux* ]] && cmd+=" -K"
      # Badge with title, command aligned below it, blank lines to separate it from fastfetch and the prompt.
      print -P "\n%K{yellow}%F{black} dotfiles %f%k  %BA new version is available%b"
      print -P "            %F{cyan}${cmd//\%/%%}%f\n"
      [[ -d $cache ]] && : >| $notified
    fi
  fi

  # Start a background check when due, unless the last attempt failed less than a day ago.
  if .dotfiles_update_due $checked $days && .dotfiles_update_due $failed 1; then
    (
      mkdir -p $cache || exit
      local out
      out=$(GIT_TERMINAL_PROMPT=0 GIT_HTTP_LOW_SPEED_LIMIT=1000 GIT_HTTP_LOW_SPEED_TIME=5 \
        command git ls-remote $repo refs/heads/master 2>/dev/null)
      local sha=${out%%[[:space:]]*}
      if [[ $sha == [0-9a-f](#c40) ]]; then
        print -r -- $sha >| $remote_file.$$ && command mv -f $remote_file.$$ $remote_file
        : >| $checked
        command rm -f $failed
      else
        : >| $failed
      fi
    ) &>/dev/null &!
  fi

  unfunction .dotfiles_update_due
}

add-zsh-hook precmd _dotfiles_update_check
