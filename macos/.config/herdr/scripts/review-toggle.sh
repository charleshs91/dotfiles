#!/bin/bash
# Toggle the herdr-review (alexeyco.review) pane: close it if one is open in
# the active workspace, otherwise start a review.
set -euo pipefail

herdr="${HERDR_BIN_PATH:-herdr}"
workspace="${HERDR_ACTIVE_WORKSPACE_ID:-}"

tab_name="tuicr"

# Prints "<pane_id> <tab_id>" for each review pane in the active workspace.
review_panes() {
  "$herdr" pane list | jq -r --arg ws "$workspace" '
    .result.panes[]
    | select(.label == "review")
    | select($ws == "" or .workspace_id == $ws)
    | "\(.pane_id) \(.tab_id)"'
}

existing=$(review_panes)

if [[ -n "$existing" ]]; then
  while read -r pane_id _; do
    "$herdr" plugin pane close "$pane_id" >/dev/null
  done <<<"$existing"
  exit 0
fi

"$herdr" plugin action invoke alexeyco.review.open >/dev/null

# The action opens the pane asynchronously; wait up to ~3s, then name its tab.
for _ in {1..30}; do
  opened=$(review_panes)
  if [[ -n "$opened" ]]; then
    while read -r _ tab_id; do
      "$herdr" tab rename "$tab_id" "$tab_name" >/dev/null
    done <<<"$opened"
    exit 0
  fi
  sleep 0.1
done
