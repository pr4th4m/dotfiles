#!/bin/bash
# Single entrypoint used by every k9s plugin.
# Usage: run.sh [--tab <title>] <script|command> [args...]
#   - <script> is looked up in this directory first, so plugins never need
#     absolute paths (k9s runs commands from an unpredictable cwd).
#   - --tab opens the command in a new kitty tab that stays open afterwards.

DIR="$(cd "$(dirname "$0")" && pwd)"
export PATH="/opt/homebrew/bin:$HOME/.krew/bin:$PATH"

TITLE=""
if [[ "$1" == "--tab" ]]; then
  TITLE="$2"
  shift 2
fi

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 [--tab <title>] <script|command> [args...]" >&2
  exit 1
fi

[[ -x "$DIR/$1" ]] && set -- "$DIR/$1" "${@:2}"

if [[ -n "$TITLE" ]]; then
  # New kitty tab does not inherit k9s env; forward creds only when set.
  ENV_ARGS=()
  for var in OCI_CLI_KEY_CONTENT; do
    [[ -n "${!var:-}" ]] && ENV_ARGS+=(--env "$var=${!var}")
  done
  exec kitty @ launch --type=tab --add-to-session=. --tab-title "$TITLE" --hold \
    "${ENV_ARGS[@]}" env "PATH=$PATH" "$@"
fi
exec "$@"
