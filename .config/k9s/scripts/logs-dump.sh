#!/bin/bash
# Dump pod/container logs to a timestamped file.
# Usage: logs-dump.sh <context> <namespace> <pod> [container]
CONTEXT="$1"; NS="$2"; POD="$3"; CONTAINER="$4"

DIR="${K9S_LOG_DIR:-$HOME/k9s-logs}"
mkdir -p "$DIR"
printf -v TS '%(%Y%m%d-%H%M%S)T' -1
FILE="$DIR/${POD}${CONTAINER:+-$CONTAINER}-$TS.log"

ARGS=(--context "$CONTEXT" -n "$NS" --timestamps)
if [[ -n "$CONTAINER" ]]; then
  ARGS+=("$POD" -c "$CONTAINER")
else
  ARGS+=("$POD" --all-containers --prefix)
fi

if kubectl logs "${ARGS[@]}" >"$FILE"; then
  echo "Saved $(wc -l <"$FILE" | tr -d ' ') lines to $FILE"
else
  echo "kubectl logs failed"
fi
read -r -p "Press enter to continue"
