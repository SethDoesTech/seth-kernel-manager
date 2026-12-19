#!/bin/bash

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
    --backtitle "SKM V0 Beta" \
    --no-tags \
    --cancel-label "Back" \
    --menu "Select a local kernel:" 15 70 5 \
    "${kernels[@]}") || exit 0

# This displays the selected kernel directory for testing.
dialog --msgbox "Selected kernel: $tree" 10 70