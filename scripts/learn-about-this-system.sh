#!/bin/bash

echo "Kernel: $(uname -rm)"
echo "Processor: $(grep -m 1 'model name' /proc/cpuinfo | cut -d ':' -f 2 | sed 's/^ *//')"