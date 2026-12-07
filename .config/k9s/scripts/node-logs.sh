#!/bin/bash
# Stream host journal logs of a node through a privileged node-debugger pod.
# Usage: node-logs.sh <context> <node> <unit|all|kernel>
# The debugger pod is left behind in the default namespace; delete it when done.
CONTEXT="$1"; NODE="$2"; UNIT="$3"

case "$UNIT" in
  all)    JARGS="" ;;
  kernel) JARGS="-k" ;;
  *)      JARGS="-u $UNIT" ;;
esac

kubectl debug "node/$NODE" -it --context "$CONTEXT" \
  --image=docker.io/library/alpine:3.23 --profile=sysadmin \
  -- chroot /host sh -c "journalctl $JARGS -n 500 --no-pager -f"
