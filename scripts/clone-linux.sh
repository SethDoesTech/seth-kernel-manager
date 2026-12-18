#!/bin/bash

# This gets the latest kernel releases from the web and declares them
# as variables to be used for display in the TUI.
releases=$(curl -fsSL https://www.kernel.org/releases.json)
mainline=$(echo "$releases" | jq -r '.releases[] | select(.moniker == "mainline") | .version')
stable=$(echo "$releases" | jq -r '.latest_stable.version')
# Display the information in a user-friendly format
echo "Current mainline: $mainline"
echo "Current stable: $stable"

echo "Cloning commands are not implemented yet."

if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is not installed."
    exit 1
fi