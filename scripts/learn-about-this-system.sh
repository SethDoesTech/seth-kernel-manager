#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Seth Langer
# Part of Seth Kernel Manager (SKM).
# See LICENSE and NOTICE for applicable terms.

echo "Distribution: $(grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2- | tr -d '"')"
echo "Kernel: $(uname -rm)"
echo "Processor: $(grep -m 1 'model name' /proc/cpuinfo | cut -d ':' -f 2 | sed 's/^ *//')"
echo "RAM: $(free -h | awk '/^Mem:/ {print $2}')"
echo "Display Adapter: $(lspci | grep -Ei 'VGA|3D|Display' | sed 's/.*: //')"