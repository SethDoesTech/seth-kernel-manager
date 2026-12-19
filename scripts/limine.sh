#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Seth Langer
# Part of Seth Kernel Manager (SKM).
# See LICENSE and NOTICE for applicable terms.

# This defines the directories used by Limine and SKM.
esp="/boot/efi"
limine="$esp/EFI/Limine/limine.conf"
destination="$esp/EFI/Linux"
uki_dir="/boot/skm"

# This checks if the EFI partition is mounted.
if ! sudo mountpoint -q "$esp"; then
    dialog --msgbox "EFI partition is not mounted." 10 60
    exit 1
fi

# This obtains permission to access the EFI partition.
clear
sudo -v || exit 1

# This checks if the Limine configuration exists.
if ! sudo test -f "$limine"; then
    dialog --msgbox "Limine configuration not found." 10 60
    exit 1
fi

# This creates a temporary directory for configuration editing.
work=$(mktemp -d) || exit 1
trap 'rm -r -- "$work"' EXIT

# This copies the current configuration for viewing or editing.
read_config() {
    sudo cat "$limine" > "$work/original.conf" &&
        cp "$work/original.conf" "$work/limine.conf"
}

# This backs up and applies the modified configuration.
apply_config() {
    local temp

    if ! sudo mountpoint -q "$esp"; then
        dialog --msgbox "EFI partition is not mounted." 10 60
        return 1
    fi

    if ! sudo cmp -s "$work/original.conf" "$limine"; then
        dialog --msgbox "Limine configuration changed externally. Try again." 10 70
        return 1
    fi

    sudo cp --backup=numbered \
        "$limine" "$limine.backup" || return 1

    temp=$(sudo mktemp "$limine.skm-XXXXXX") || return 1

    if sudo cp "$work/limine.conf" "$temp" &&
        sudo mv "$temp" "$limine"; then
        sync
        return 0
    fi

    sudo rm -f -- "$temp"
    return 1
}

# This displays the current Limine configuration.
view_config() {
    if read_config; then
        dialog --title "Current Limine Configuration" \
            --textbox "$work/limine.conf" 20 80
    else
        dialog --msgbox "Unable to read Limine configuration." 10 60
    fi
}

# This finds generated UKIs and allows the user to install one.
add_kernel() {
    local kernels=()
    local file image filename release target required available temp

    # This searches for generated UKIs with elevated permissions.
    while IFS= read -r -d '' file; do
        kernels+=("$file" "$(basename "$file")")
    done < <(sudo find "$uki_dir" -maxdepth 1 -type f -name '*.efi' -print0)
    if [[ ${#kernels[@]} -eq 0 ]]; then
        dialog --msgbox "No generated UKIs found." 10 60
        return 1
    fi

    image=$(dialog --stdout \
        --title "Install Kernel" \
        --backtitle "SKM" \
        --no-tags \
        --cancel-label "Back" \
        --menu "Select a kernel to add to Limine:" 15 70 5 \
        "${kernels[@]}") || return 0

    filename=$(basename "$image")
    release="${filename%.efi}"
    target="$destination/$filename"

    # This checks if the kernel release name is valid.
    if [[ ! "$release" =~ ^[a-zA-Z0-9._+-]+$ ]]; then
        dialog --msgbox "Invalid kernel release name." 10 60
        return 1
    fi

    read_config || return 1

    # This prevents duplicate boot entries.
    if grep -Fiq "boot():/EFI/Linux/$filename" "$work/limine.conf"; then
        dialog --msgbox "This kernel already has a Limine entry." 10 60
        return 1
    fi

    # This asks before making changes to the EFI partition.
dialog --defaultno --yesno \
    "Add $release to Limine?" 10 70 || return 0

    if ! sudo mountpoint -q "$esp"; then
        dialog --msgbox "EFI partition is not mounted." 10 60
        return 1
    fi

    sudo mkdir -p "$destination" || return 1

    # This checks if the UKI already exists on the EFI partition.
    if sudo test -e "$target"; then
        if ! sudo cmp -s "$image" "$target"; then
            dialog --msgbox "A different UKI with this name already exists." 10 70
            return 1
        fi
    else

        # This checks the available space on the EFI partition.
        required=$(sudo stat -c %s "$image") || return 1
        available=$(sudo df -B1 --output=avail "$esp" | tail -n 1)

        if [[ ! "$available" =~ ^[[:space:]]*[0-9]+$ ]]; then
            dialog --msgbox "Unable to determine available EFI space." 10 60
            return 1
        fi

        if (( required >= available )); then
            dialog --msgbox "Not enough space on the EFI partition." 10 60
            return 1
        fi

        # This copies and verifies the UKI before installing it.
        temp=$(sudo mktemp "$destination/.skm-XXXXXX") || return 1

        if ! sudo cp "$image" "$temp" ||
           ! sudo cmp -s "$image" "$temp" ||
           ! sudo mv "$temp" "$target"; then

            sudo rm -f -- "$temp"
            dialog --msgbox "UKI installation failed." 10 60
            return 1
        fi
    fi

    # This creates a new Limine boot entry.
    printf '\n/Linux %s\n    protocol: efi\n    path: boot():/EFI/Linux/%s\n' \
        "$release" "$filename" >> "$work/limine.conf"

    # This applies the new configuration.
    if apply_config; then
        dialog --msgbox "$release successfully added to Limine." 10 70
    else
        dialog --msgbox "Failed to update Limine configuration." 10 70
    fi
}

# This allows the user to launch their preferred text editor.
launch_editor() {
    local editor

    editor=$(dialog --stdout \
        --title "Launch Editor for Limine" \
        --inputbox "Configuration: $limine\n\nEnter your editor command (code, cosmic-edit, nano):" \
        14 75) || return 0

    # This checks if the selected editor exists.
    if ! command -v "$editor" >/dev/null 2>&1; then
        dialog --msgbox "Editor not found: $editor" 10 60
        return 1
    fi

    read_config || return 1

    # This launches the editor with the configuration file.
    clear

    if [[ "$editor" == "code" ]]; then
        code --wait "$work/limine.conf" || return 1
    else
        "$editor" "$work/limine.conf" || return 1
    fi

    # This asks before applying the edited configuration.
    dialog --yesno \
        "Save and close your editor before continuing.\n\nApply your changes to Limine?" \
        12 70 || return 0

    if apply_config; then
        dialog --msgbox "Limine configuration updated." 10 60
    else
        dialog --msgbox "Failed to update Limine configuration." 10 60
    fi
}

# This loop contains the Limine management menu.
while true; do

    choice=$(dialog --stdout \
        --title "Limine Management" \
        --backtitle "SKM" \
        --cancel-label "Back" \
        --menu "Manage your bootloader configuration:" 15 70 5 \
        1 "View current Limine configuration" \
        2 "Add a compiled kernel to Limine" \
        3 "Launch editor for Limine") || break

    case "$choice" in
        1)
            view_config
            ;;
        2)
            add_kernel
            ;;
        3)
            launch_editor
            ;;
    esac

done