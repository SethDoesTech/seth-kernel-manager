#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Seth Langer
# Part of Seth Kernel Manager (SKM).
# See LICENSE and NOTICE for applicable terms.

if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is not installed."
    exit 1
fi

# This gets the latest kernel releases from the web and declares them
# as variables to be used for display in the TUI.
releases=$(curl -fsSL https://www.kernel.org/releases.json)
mainline=$(echo "$releases" | jq -r '.releases[] | select(.moniker == "mainline") | .version')
stable=$(echo "$releases" | jq -r '.latest_stable.version')

# Display kernel selection menu
choice=$(dialog --stdout \
    --title "Clone a kernel" \
    --backtitle "SKM" \
    --ok-label "Clone" \
    --cancel-label "Back" \
    --menu "Select a kernel to clone:" 15 70 5 \
    1 "Newest Linus kernel ($mainline)" \
    2 "Current stable kernel ($stable)" \
    3 "View locally cloned kernels") || exit 0

# Execute selected cloning operation, with failure handling for each option.
case "$choice" in
    1)
        clear
        git clone --depth 1 --branch master \
            https://github.com/torvalds/linux.git \
            linux/mainline
        ;;
    2)
        clear
        git clone --depth 1 --branch "v$stable" \
            https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git \
            linux/stable
        ;;
    3)
    if [[ -f linux/mainline/Makefile ]]; then
        local_mainline=$(make -s -C linux/mainline kernelversion)
    else
        local_mainline="Not cloned"
    fi

    if [[ -f linux/stable/Makefile ]]; then
        local_stable=$(make -s -C linux/stable kernelversion)
    else
        local_stable="Not cloned"
    fi

    dialog --title "Local kernels" \
        --msgbox "Mainline: $local_mainline\nStable: $local_stable" 10 60
    ;;
esac