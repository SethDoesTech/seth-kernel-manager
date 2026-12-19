## Seth Kernel Manager 
is a TUI program designed for managing Linux kernels in compatibility with Starch Linux. 

I'm currently only planning on making this program for me and compatible with the systems I use, though
I'll provide some instruction if you'd like to give it a go. 

`AI is used to assist in development.`

Here is the desired function of the program:

1. You should be able to clone the current RC and current stable Kernel within the TUI

2. You should be able to copy your current kernel configuration easily

3. You should be able to launch menuconfig for direct modifications into a new window via the TUI

4. You should be able to to compile the kernel and it's modules via a few button presses

5. You should be able to reliably generate your UKI and add it to Limine via the TUI

6. You should be able to adjust your Limine configuration via the TUI, even if it only gives you directories and instructions to make entries manually

## Custom profile management

I'll give an example of a kernel configuration workflow which will hopefully help this system make sense. It's even a little complicated for me, lol.

Let's say you import the running configuration and add a custom kernel suffix, a pretty standard procedure. Now you launch `menuconfig` and change a few things, as one does.

The configuration that `menuconfig` opens will contain your imported settings and custom kernel suffix. When saving your modified configuration, give it a new filename, such as `.config-alderlake`. Custom configuration profiles must begin with `.config-` to be detected by SKM.

When you select this new configuration for compilation, SKM will copy it into `.config` and leave your custom configuration profile unchanged. It will also create a numbered backup of the previous `.config` before replacing it.

SKM then runs `make olddefconfig` to resolve configuration dependencies before compilation.

This allows you to maintain and reuse multiple configuration profiles within a single kernel source tree without losing your previous configurations.


Personal dependency reference:
`bash`
`dialog`
`jq`
`bc`

Instructions and info:
The included Linux folder is where your selected kernel is cloned