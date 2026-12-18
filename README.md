Seth Kernel Manager is a TUI program designed for managing Linux kernels in compatibility with Starch Linux. 

I'm currently only planning on making this program for me and compatible with the systems I use, though
I'll provide some instruction if you'd like to give it a go. 

AI is used to assist in development.

Here is the desired function of the program:

1. You should be able to clone the current RC and current stable Kernel within the TUI

2. You should be able to copy your current terminal configuration easily

3. You should be able to launch menuconfig for direct modifications into a new window via the TUI

4. You should be able to to compile the kernel and it's modules via a few button presses

5. You should be able to reliably generate your UKI and add it to Limine via the TUI

6. You should be able to adjust your Limine configuration via the TUI, even if it only gives you
directories and instructions to make entries manually


Personal dependency reference:
Bash(duh)
dialog
jq

Instructions and info:
Make sure all scripts are executable and run the 'skm.sh' script
The included Linux folder is where your selected kernel is cloned