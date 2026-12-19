#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Seth Langer
# Part of Seth Kernel Manager (SKM).
# See LICENSE and NOTICE for applicable terms.

# This checks if the required commands are available.
for dependency in make mkinitcpio sudo; do
    if ! command -v "$dependency" >/dev/null 2>&1; then
        dialog --msgbox "Missing dependency: $dependency" 10 60
        exit 1
    fi
done

# This creates an empty array for compiled kernels.
kernels=()

# This searches for compiled kernel images and their versions.
for dir in "$PWD"/linux/*/; do
    if [[ -s "$dir/arch/x86/boot/bzImage" ]]; then
        version=$(cat "$dir/include/config/kernel.release") || continue
        name=$(basename "$dir")

        kernels+=("$dir" "$name ($version)")
    fi
done

# This displays an error if no compiled kernels are found.
if [[ ${#kernels[@]} -eq 0 ]]; then
    dialog --msgbox "No compiled kernels found." 10 60
    exit 1
fi

# This allows the user to select a compiled kernel.
tree=$(dialog --stdout \
    --title "Module Installation and UKI Generation" \
    --backtitle "SKM" \
    --no-tags \
    --cancel-label "Back" \
    --menu "Select a compiled kernel:" 15 70 5 \
    "${kernels[@]}") || exit 0

# This gets the selected kernel's release name and image.
release=$(cat "$tree/include/config/kernel.release") || exit 1
image="$tree/arch/x86/boot/bzImage"
output="/boot/skm/$release.efi"

# This checks if the configuration has changed since compilation.
if [[ "$tree/.config" -nt "$image" ]]; then
    dialog --msgbox "Configuration has changed. Recompile the kernel first." 10 70
    exit 1
fi

# This prevents overwriting the running kernel or installed modules.
if [[ "$release" == "$(uname -r)" || -e "/usr/lib/modules/$release" ]]; then
    dialog --msgbox "This kernel release is already installed. Use a unique kernel name." 10 70
    exit 1
fi

# This checks if the system's kernel command line is available.
if [[ ! -r /etc/kernel/cmdline ]]; then
    dialog --msgbox "Kernel command line not found." 10 60
    exit 1
fi

# This asks the user before installing modules and generating the UKI.
dialog --yesno \
    "Install modules and generate a UKI for $release?" \
    12 70 || exit 0

# This starts a timer.
SECONDS=0
clear

# This installs the compiled kernel modules.
if ! sudo make -C "$tree" modules_install; then
    dialog --msgbox "Module installation failed." 10 60
    exit 1
fi

# This creates a directory for generated UKIs.
sudo mkdir -p /boot/skm || exit 1

# This generates the unified kernel image.
if sudo mkinitcpio \
    -k "$release" \
    --kernelimage "$image" \
    --cmdline /etc/kernel/cmdline \
    -U "$output.partial"; then

    sudo mv -- "$output.partial" "$output" || exit 1

    minutes=$((SECONDS / 60))
    seconds=$((SECONDS % 60))

    dialog --msgbox \
        "Modules installed and UKI generated successfully.\n\nKernel: $release\nUKI: $output\nTime: ${minutes}m ${seconds}s" \
        15 70
else
    dialog --msgbox "UKI generation failed." 10 60
    exit 1
fi