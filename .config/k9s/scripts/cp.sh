#!/bin/bash
# Copy files to/from a pod.
# Usage: cp.sh <context> <namespace> <pod> <container|""> <download|upload> <remote-path> <local-path>
CONTEXT="$1"; NS="$2"; POD="$3"; CONTAINER="$4"; DIRECTION="$5"; REMOTE="$6"; LOCAL="${7/#\~/$HOME}"

ARGS=(--context "$CONTEXT")
[[ -n "$CONTAINER" ]] && ARGS+=(-c "$CONTAINER")

if [[ "$DIRECTION" == "upload" ]]; then
  SRC="$LOCAL"; DST="$NS/$POD:$REMOTE"
else
  mkdir -p "$(dirname "$LOCAL")"
  SRC="$NS/$POD:$REMOTE"; DST="$LOCAL"
fi

echo "kubectl cp $SRC -> $DST"
kubectl cp "${ARGS[@]}" "$SRC" "$DST" && echo "done" || echo "failed (note: kubectl cp needs 'tar' in the container)"
read -r -p "Press enter to continue"
