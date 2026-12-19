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

# This menu displays the detected kernels for the user to choose from.
tree=$(dialog --stdout \
    --title "Kernel Configuration" \
    --backtitle "SKM" \
    --no-tags \
    --cancel-label "Back" \
    --menu "Select a local kernel:" 15 70 5 \
    "${kernels[@]}") || exit 0

# This loop allows the user to perform multiple configuration operations
# without having to select the kernel again.
while true; do

    choice=$(dialog --stdout \
        --title "Kernel Configuration" \
        --backtitle "SKM" \
        --cancel-label "Back" \
        --menu "Configure the selected kernel:" 15 70 5 \
    1 "Import running kernel configuration" \
    2 "Launch menuconfig" \
    3 "Set custom kernel name" \
    4 "Reset to default configuration") || break

    case "$choice" in
        1)
            # This checks if the running kernel configuration is available.
            if [[ ! -r /proc/config.gz ]]; then
                dialog --msgbox "Running kernel configuration unavailable." 10 60
                continue
            fi

            # This asks before replacing an existing configuration.
            if [[ -f "$tree/.config" ]]; then
                dialog --yesno "Replace the existing configuration?" 10 60 || continue
            fi

            # This copies the running configuration and adapts it to the selected kernel.
            clear
            if zcat /proc/config.gz > "$tree/.config" &&
                make -C "$tree" olddefconfig; then
                dialog --msgbox "Kernel configuration imported." 10 60
            else
                dialog --msgbox "Configuration import failed." 10 60
            fi
            ;;
        2)
            # This launches the kernel's native configuration interface.
            clear
            make -C "$tree" menuconfig
            ;;
        3)
            # This checks if the selected kernel has a configuration.
            if [[ ! -f "$tree/.config" ]]; then
                dialog --msgbox "A kernel configuration is required first." 10 60
                continue
            fi

            # This asks the user what name to append to the kernel.
            name=$(dialog --stdout \
                --title "Custom Kernel Name" \
                --inputbox "Enter a kernel name suffix without the dash:" \
                10 60) || continue

            # This checks if the entered name contains valid characters.
            if [[ ! "$name" =~ ^[a-zA-Z0-9._-]+$ ]]; then
                dialog --msgbox "Invalid kernel name." 10 60
                continue
            fi

            # This appends the custom name to the selected kernel configuration.
            if bash "$tree/scripts/config" \
                --file "$tree/.config" \
                --set-str LOCALVERSION "-$name"; then
                dialog --msgbox "Kernel suffix set to -$name" 10 60
            else
                dialog --msgbox "Failed to set kernel name." 10 60
            fi
            ;;
        4)
            # This asks the user before resetting the kernel configuration.
            dialog --yesno "Reset to the kernel's default configuration?" 10 60 || continue

            # This backs up the existing configuration.
            if [[ -f "$tree/.config" ]]; then
                if ! cp --backup=numbered "$tree/.config" "$tree/.config.backup"; then
                    dialog --msgbox "Configuration backup failed." 10 60
                    continue
                fi
            fi

            # This resets the kernel configuration to its defaults.
            clear
            if make -C "$tree" defconfig; then
                dialog --msgbox "Kernel configuration reset to defaults." 10 60
            else
                dialog --msgbox "Failed to reset kernel configuration." 10 60
            fi
            ;;
    esac

done