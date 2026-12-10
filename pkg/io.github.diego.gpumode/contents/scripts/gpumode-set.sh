#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# gpumode-set.sh <eco|eco2|idle|perf|max>
#
# Applies an AMD GPU power cap. Two paths:
#   1. Direct sysfs write when a udev rule made power1_cap writable by the user
#      (see system/99-gpumode.rules in the source tarball).
#   2. Fallback to the distro helper "gpu-mode-set" through pkexec.
# Exit code 3 means: no permission and no helper installed.

set -e

MODE="${1:-}"
case "$MODE" in
    eco)  CAP=90000000 ;;   # 90 W
    eco2) CAP=38000000 ;;   # 38 W, core clock stays at 300-500 MHz
    idle) CAP=25000000 ;;   # 25 W, core clock stays at 300 MHz
    perf) CAP=152000000 ;;  # 152 W, board default
    max)  CAP=197000000 ;;  # 197 W, VBIOS limit
    *) echo "gpumode: invalid mode '$MODE'" >&2; exit 1 ;;
esac

for h in /sys/class/hwmon/hwmon*; do
    [ -r "$h/name" ] || continue
    [ "$(cat "$h/name" 2>/dev/null)" = "amdgpu" ] && { HM=$h; break; }
done

if [ -n "${HM:-}" ] && [ -w "$HM/power1_cap" ]; then
    DEV=$HM/device
    [ -d "$DEV" ] || DEV=$(dirname "$HM")
    echo auto > "$DEV/power_dpm_force_performance_level" 2>/dev/null || true
    printf '%s\n' "$CAP" > "$HM/power1_cap"
    cfg="${XDG_CONFIG_HOME:-$HOME/.config}/gpumode"
    mkdir -p "$cfg"
    printf '%s\n' "$MODE" > "$cfg/mode"
    echo "gpumode: $MODE cap=$((CAP / 1000000))W (direct)"
    exit 0
fi

if command -v gpu-mode-set >/dev/null 2>&1; then
    exec pkexec gpu-mode-set "$MODE"
fi

echo "gpumode: no write access to power1_cap and no gpu-mode-set helper" >&2
exit 3
