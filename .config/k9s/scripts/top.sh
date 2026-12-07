#!/bin/bash
# Live resource usage: CPU in cores (not millicores), memory in decimal MB.
# Usage: top.sh <context> <namespace|-> <pod|node> <name>
CONTEXT="$1"; NS="$2"; KIND="$3"; NAME="$4"

ARGS=(top "$KIND" "$NAME" --context "$CONTEXT")
[[ "$KIND" == "pod" ]] && ARGS+=(--containers -n "$NS")

trap 'exit 0' INT
while true; do
  clear
  echo "$KIND/$NAME  (every 5s, ctrl-c to quit)"
  echo
  kubectl "${ARGS[@]}" 2>&1 | awk '{
    for (i = 1; i <= NF; i++) {
      if ($i ~ /^[0-9]+m$/)       $i = sprintf("%.3f", $i / 1000)
      else if ($i ~ /^[0-9]+Ki$/) $i = sprintf("%.2fMB", $i * 1024 / 1e6)
      else if ($i ~ /^[0-9]+Mi$/) $i = sprintf("%.2fMB", $i * 1048576 / 1e6)
      else if ($i ~ /^[0-9]+Gi$/) $i = sprintf("%.2fMB", $i * 1073741824 / 1e6)
    }
    print
  }' | column -t
  sleep 5
done
