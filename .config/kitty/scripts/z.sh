#!/bin/zsh
# Overlay (kitty.conf), runs without ~/.zshrc for a fast start.
path=(/opt/homebrew/bin $path)
export FZF_DEFAULT_OPTS=${FZF_DEFAULT_OPTS-"--layout=reverse --border"}

selected=$(zoxide query -i)

if [[ -n "$selected" ]]; then
  kitten @ launch --type=tab --add-to-session=. --cwd "$selected"
fi
