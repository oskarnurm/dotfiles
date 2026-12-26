#!/bin/bash

DIRS=(
  "$HOME/dotfiles"
  "$HOME/projects"
)

# print search roots to make them selectable
selected=$({
  printf '%s\n' "${DIRS[@]}"
  fd . "${DIRS[@]}" --follow --hidden --max-depth=4 --exclude .git
} | sed "s|^$HOME/||" | fzf --margin 30%)

[[ ! $selected ]] && exit 0

selected="$HOME/$selected"
selected_name=$(basename "$selected" | tr . _)

# A directory opens a shell in it; a file opens in nvim, started in the file's directory
if [[ -d $selected ]]; then
  dir="$selected"
  cmd=()
else
  dir=$(dirname "$selected")
  cmd=(nvim -- "$selected")
fi

if [[ -z "$TMUX" ]]; then
  if tmux has-session 2>/dev/null; then
    tmux new-window -n "$selected_name" -c "$dir" "${cmd[@]}"
    tmux attach-session
  else
    tmux new-session -s main -n "$selected_name" -c "$dir" "${cmd[@]}"
  fi
else
  tmux new-window -n "$selected_name" -c "$dir" "${cmd[@]}"
fi
