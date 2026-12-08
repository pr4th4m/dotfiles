#!/bin/bash
# Pick several pods with fzf (tab to multi-select) and tail them with stern.
# Usage: stern-pick.sh <namespace> <context>
NAMESPACE="$1"; KCONTEXT="$2"

# fzf runs the list command itself, so the picker opens instantly and fills in
# as kubectl responds (instead of a blank wait before anything appears).
printf -v LIST_CMD 'kubectl get pods --context %q -n %q --no-headers -o custom-columns=:metadata.name' \
  "$KCONTEXT" "$NAMESPACE"
PODS=$(FZF_DEFAULT_COMMAND="$LIST_CMD" fzf -m --layout=reverse \
  --prompt="pods ($NAMESPACE)> " --header="tab: select, enter: confirm")

if [[ -z "$PODS" ]]; then
  echo "No pods selected"
  exit 0
fi

# Anchored alternation so e.g. "api-1" doesn't also match "api-10".
REGEX="^($(echo "$PODS" | paste -sd'|' -))\$"

exec "$(dirname "$0")/stern.sh" "$REGEX" "$NAMESPACE" "$KCONTEXT"
