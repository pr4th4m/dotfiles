#!/bin/zsh
# ~/.config/kitty/scripts/tab_switch.sh
# Overlay (kitty.conf), runs without ~/.zshrc for a fast start. fzf opens at
# once and receives the tab list while `kitten @ ls` + jq are still running.
set -euo pipefail
path=(/opt/homebrew/bin $path)

SOCKET="${KITTY_LISTEN_ON:-}"

# jaq (brew install jaq) starts faster than jq, which matters here
[[ -x /opt/homebrew/bin/jaq ]] && : ${JQ_BIN:=jaq}
: ${JQ_BIN:=jq}

kitty_cmd() {
    if [[ -n "$SOCKET" ]]; then
        kitten @ --to "$SOCKET" "$@"
    else
        kitten @ "$@"
    fi
}

chosen=$(kitty_cmd ls | "$JQ_BIN" -r '
  .[] as $osw
  # Index tabs by their real position in the (kitty) tab list first — this
  # is the same order tab_bar.py renders (it physically reorders tabs to
  # match its sections), so idx here is exactly the number shown in the
  # vertical tab bar.
  # kitty reports the session per window, not per tab
  | ($osw.tabs | map(. + {sn: ([.windows[].session_name | select(. != null and . != "")] | first // "")})) as $tabs
  | ([$tabs[] | select(.is_focused) | .sn] | first // "") as $cursess
  | ($tabs | to_entries) as $entries
  | ($entries | map(
      .key as $k | .value as $t
      | (if $t.sn == "" then $cursess else $t.sn end) as $sess
      # Number within the session, like the tab bar (tabs without a session
      # are shown in every session, so they count too).
      | ([$entries[] | select(.key <= $k) | select(.value.sn == "" or .value.sn == $sess)] | length) as $idx
      | {idx: $idx, sess: $sess, id: $t.id, title: $t.title, is_focused: $t.is_focused})) as $indexed
  | ($indexed[] | select(.is_focused) | .id) as $current
  | ($indexed | map(.id)) as $ids
  | (($osw.active_tab_history // []) | reverse) as $hist_desc
  | ($hist_desc - [$current]) as $hist_no_current
  | ($ids - ([$current] + $hist_no_current)) as $remaining
  | ([$current] + $hist_no_current + $remaining) as $order
  | [ $order[] as $id | ($indexed[] | select(.id == $id) | select(.is_focused | not)) ]
  | .[]
  | "\(.sess):\(.idx)  \(.title)\t\(.id)"
' | fzf --prompt="tab> " \
        --layout=reverse \
        --delimiter=$'\t' \
        --with-nth=1 \
        --bind='load:transform:[[ $FZF_TOTAL_COUNT -gt 0 ]] || echo abort')

[[ -n "$chosen" ]] || exit 0

chosen_id=${chosen##*$'\t'}
kitty_cmd focus-tab --match "id:$chosen_id"
