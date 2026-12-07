#!/bin/bash
# Run a kubectl rollout action on a workload.
# Usage: rollout.sh <context> <namespace> <kind> <name> <status|history|restart|undo>
CONTEXT="$1"; NS="$2"; KIND="$3"; NAME="$4"; ACTION="$5"

if [[ "$ACTION" == "restart" || "$ACTION" == "undo" ]]; then
  read -r -p "rollout $ACTION $KIND/$NAME in $NS? [y/N] " ok
  [[ "$ok" == "y" ]] || exit 0
fi

kubectl rollout "$ACTION" --context "$CONTEXT" -n "$NS" "$KIND/$NAME"
[[ "$ACTION" == "restart" ]] && kubectl rollout status --context "$CONTEXT" -n "$NS" "$KIND/$NAME"
read -r -p "Press enter to continue"
