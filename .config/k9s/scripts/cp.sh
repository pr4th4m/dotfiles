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
if ! kubectl cp "${ARGS[@]}" "$SRC" "$DST"; then
  # No tar in container: stream a single file through cat instead.
  echo "kubectl cp failed, retrying single file via cat (no tar needed)"
  if [[ "$DIRECTION" == "upload" ]]; then
    kubectl exec -i "${ARGS[@]}" -n "$NS" "$POD" -- sh -c 'cat > "$1"' sh "$REMOTE" < "$LOCAL"
  else
    kubectl exec "${ARGS[@]}" -n "$NS" "$POD" -- cat "$REMOTE" > "$LOCAL"
  fi && echo "done" || echo "failed (cat fallback needs a shell/cat in the container and a single file)"
else
  echo "done"
fi
read -r -p "Press enter to continue"
