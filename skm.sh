#!/bin/bash

choice=$(dialog --stdout --title "Seth Kernel Manager" \
    --backtitle "SKM V0 Beta" \
    --menu "Welcome to SKM" 10 50 70 \
    1 "Learn about this system" )

case $choice in
    1)
        dialog --msgbox "$(bash scripts/learn-about-this-system.sh)" 10 50
        ;;
esac