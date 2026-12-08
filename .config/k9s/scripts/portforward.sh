#!/bin/bash
# Port-forward a pod or service, optionally opening it in the browser.
# Usage: portforward.sh <context> <namespace> <kind> <name> <local-port> <remote-port> [open]
# <kind> is the k9s resource name (pods, services); kubectl accepts plurals.
CONTEXT="$1"; NS="$2"; KIND="$3"; NAME="$4"; LOCAL="$5"; REMOTE="$6"; OPEN="$7"

if [[ "$OPEN" == "true" ]]; then
  (sleep 2 && open "http://localhost:${LOCAL}") &
fi

echo "kubectl port-forward $KIND/$NAME $LOCAL:$REMOTE (ctrl-c to stop)"
kubectl port-forward --context "$CONTEXT" -n "$NS" "$KIND/$NAME" "${LOCAL}:${REMOTE}"
