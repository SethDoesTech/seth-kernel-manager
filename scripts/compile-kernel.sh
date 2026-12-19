#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Seth Langer
# Part of Seth Kernel Manager (SKM).
# See LICENSE and NOTICE for applicable terms.

# This creates an empty array for the detected kernel sources.
kernels=()

# This searches the linux folder for kernel sources and gets their versions.
for dir in "$PWD"/linux/*/; do
    if [[ -f "$dir/Makefile" ]]; then
        version=$(make -s -C "$dir" kernelversion) || continue
        name=$(basename "$dir")

        kernels+=("$dir" "$name ($version)")
    fi
done

# This displays an error if no kernel sources are found.
if [[ ${#kernels[@]} -eq 0 ]]; then
    dialog --msgbox "No local kernel sources found." 10 60
    exit 1
fi

# This checks if the required compilation packages are installed.
for dependency in make gcc bc bison flex ld pahole; do
    if ! command -v "$dependency" >/dev/null 2>&1; then
        dialog --msgbox "Missing dependency: $dependency" 10 60
        exit 1
    fi
done

# This allows the user to select which kernel to compile.
tree=$(dialog --stdout \
    --title "Kernel Compilation" \
    --backtitle "SKM" \
    --no-tags \
    --cancel-label "Back" \
    --menu "Select a kernel to compile:" 15 70 5 \
    "${kernels[@]}") || exit 0

# This checks if the selected kernel has a configuration.
# This creates an empty array for detected configurations.
configs=()

# This searches the selected kernel for configuration files.
for file in "$tree"/.config "$tree"/.config-*; do
    if [[ -f "$file" && -s "$file" ]]; then
        name=$(basename "$file")
        configs+=("$file" "$name")
    fi
done

# This displays an error if no configurations are found.
if [[ ${#configs[@]} -eq 0 ]]; then
    dialog --msgbox "No kernel configurations found." 10 60
    exit 1
fi

# This allows the user to select a configuration.
config=$(dialog --stdout \
    --title "Kernel Configuration Selection" \
    --backtitle "SKM" \
    --no-tags \
    --cancel-label "Back" \
    --menu "Select a configuration to compile with:" 15 70 5 \
    "${configs[@]}") || exit 0

# This makes the selected configuration active.
if [[ "$config" != "$tree/.config" ]]; then
    if ! cp --backup=numbered "$config" "$tree/.config"; then
        dialog --msgbox "Failed to apply configuration." 10 60
        exit 1
    fi
fi

# This updates the selected configuration.
if ! make -C "$tree" olddefconfig; then
    dialog --msgbox "Failed to update configuration." 10 60
    exit 1
fi

# This detects the number of available processor threads.
max_threads=$(nproc)

# This allows the user to choose how many threads to compile with.
threads=$(dialog --stdout \
    --title "Compilation Threads" \
    --backtitle "SKM" \
    --inputbox "Available threads: $max_threads\nEnter the number of threads to use:" \
    12 60 "$max_threads") || exit 0

# This checks if the entered thread count is valid.
if [[ ! "$threads" =~ ^[1-9][0-9]*$ ]]; then
    dialog --msgbox "Invalid thread count." 10 60
    exit 1
fi

# This asks the user before starting compilation.
dialog --yesno "Compile $(basename "$tree") using $threads threads?" \
    10 70 || exit 0

# This starts a timer before compilation.
SECONDS=0

# This compiles the kernel and saves the compilation output to a log.
clear
set -o pipefail

if make -C "$tree" -j"$threads" 2>&1 | tee "$tree/build.log"; then

    # This calculates how long the compilation took.
    hours=$((SECONDS / 3600))
    minutes=$((SECONDS % 3600 / 60))
    seconds=$((SECONDS % 60))

    dialog --msgbox "Kernel compilation completed successfully.\n\nBuild time: ${hours}h ${minutes}m ${seconds}s" 12 65
else
    dialog --textbox "$tree/build.log" 20 80
    exit 1
fi