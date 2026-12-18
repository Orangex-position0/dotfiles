#!/bin/sh

export PATH="/opt/homebrew/bin:/usr/bin:/bin"

paneru subscribe --json | jq --unbuffered -r '
    select(.event == "virtual_workspace_changed" or .event == "windows_changed"
        or .event == "display_changed")
    | .event
' | while IFS= read -r event; do
    sketchybar --trigger paneru_spaces_changed
done
