# #!/bin/zsh
#
# selected=$(fd -e sh -d 1 . ~/scripts 2>/dev/null | awk -F'/' '{
#     f=$NF
#     if (f ~ /^oci/) print "\033[31m" f "\033[0m"
#     else if (f ~ /^ope/) print "\033[34m" f "\033[0m"
#     else print f
# }' | fzf --cycle --ansi --prompt="Clusters> ")
#
# # strip ansi codes — pure zsh, no external process
# setopt extended_glob
selected=${selected//$'\e'\[[0-9;]#m/}
#
# if [[ -n "$selected" ]]; then
#   kitty @ launch --type=tab zsh -i -c "~/scripts/$selected"
# fi

#!/bin/zsh
# Overlay (kitty.conf), runs without ~/.zshrc for a fast start.
path=(/opt/homebrew/bin $path)

selected=$(fd -e sh -d 1 . ~/scripts 2>/dev/null | awk -F'/' '{
    f=$NF
    if (f ~ /^oci/) print "\033[31m" f "\033[0m"
    else if (f ~ /^ope/) print "\033[34m" f "\033[0m"
    else print f
}' | sk --cycle --ansi --prompt="Clusters> " --reverse --no-multi --tiebreak=score,index)

# strip ansi codes — pure zsh, no external process
setopt extended_glob
selected=${selected//$'\e'\[[0-9;]#m/}

if [[ -n "$selected" ]]; then
  kitten @ launch --type=tab --add-to-session=. zsh -i -c "~/scripts/$selected"
fi
