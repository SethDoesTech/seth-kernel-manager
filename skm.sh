#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Seth Langer
# Part of Seth Kernel Manager (SKM).
# See LICENSE and NOTICE for applicable terms.

# This script is the TUI you interact with. Built with dialog, a TUI builder for Bash. 

# This loop is where the whole menu is contained. Unless the user hits cancel and puts Bash into the
# break condition, this loop doesn't end. 
while true; do

choice=$(dialog --stdout --title "Seth Kernel Manager" \
    --backtitle "SKM V1.0 Release" \
    --menu "Welcome to SKM" 15 50 8 \
    1 "Learn about this system"  \
    2 "Clone a kernel" \
    3 "Configure kernel" \
    4 "Compile kernel" \
    5 "Install modules and generate UKI" \
    6 "Manage Limine boot entries") || break

# These are what executes when an option is chosen:
case $choice in
    1)
        dialog --msgbox "$(bash scripts/learn-about-this-system.sh)" 10 70
        ;;
    2)
        bash scripts/clone-linux.sh
        ;;
    3)
        bash scripts/configure-kernel.sh
        ;;
    4)
        bash scripts/compile-kernel.sh
        ;;
    5)
        bash scripts/generate-uki.sh
        ;;
    6)
        bash scripts/limine.sh
        ;;
esac

done
# This clear serves to empty the terminal when the program is exited
clear