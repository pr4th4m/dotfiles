# #!/bin/zsh
#
# CREDS_FILE="$HOME/.creds.txt.age"
# IDENTITY="$HOME/.age/key.txt"
#
# creds=$(age -d -i "$IDENTITY" "$CREDS_FILE")
# selected=$(echo "$creds" | cut -d: -f1 | fzf --prompt="Credentials> ")
#
# if [[ -n "$selected" ]]; then
#   password=$(echo "$creds" | awk -F: -v user="$selected" '$1 == user { $1=""; sub(/^:/,""); print }')
#   echo -n "$password" | pbcopy
#   kitty @ close-window
# fi

#!/bin/zsh
# Overlay (kitty.conf). The passphrase-protected identity is unlocked first
# (age needs the tty before sk takes it over). sk then starts at once and
# receives entries while age is still decrypting; only the name field is
# shown or searched.
path=(/opt/homebrew/bin $path)

CREDS_FILE="$HOME/.creds.txt.age"
IDENTITY="$HOME/.age/key.txt.age"

identity=$(age -d "$IDENTITY") || exit 1

line=$(age -d -i <(print -r -- "$identity") "$CREDS_FILE" |
  sk --prompt="Credentials> " --reverse --no-multi --tiebreak=score,index \
     --delimiter=: --with-nth=1 --nth=1)
unset identity

if [[ -n "$line" ]]; then
  setopt extended_glob
  password=${line#*:}                     # keep any colons in the password
  password=${password%%[[:space:]]##}     # trim trailing whitespace
  print -rn -- "$password" | pbcopy
fi
