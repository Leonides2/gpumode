#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# gpumode-status.sh - read-only status source for the GPU Mode applet.
# Prints key=value lines. Never writes anything.

hwmon_by_name() {
    for h in /sys/class/hwmon/hwmon*; do
        [ -r "$h/name" ] || continue
        [ "$(cat "$h/name" 2>/dev/null)" = "$1" ] && { printf '%s\n' "$h"; return 0; }
    done
    return 1
}

cpu_temp_raw() {
    for h in /sys/class/hwmon/hwmon*; do
        [ -r "$h/name" ] || continue
        case "$(cat "$h/name" 2>/dev/null)" in
            k10temp|coretemp) cat "$h/temp1_input" 2>/dev/null; return 0 ;;
        esac
    done
    return 1
}

cfg="${XDG_CONFIG_HOME:-$HOME/.config}/gpumode/mode"

mode=""
[ -r "$cfg" ] && mode=$(tr -d '[:space:]' < "$cfg")
if [ -z "$mode" ] && [ -r /etc/gpu-mode.conf ]; then
    # Compatibility with the system-wide helper install.
    mode=$(tr -d '[:space:]' < /etc/gpu-mode.conf)
fi
[ -n "$mode" ] || mode="unknown"

HM=$(hwmon_by_name amdgpu) || {
    echo "mode=$mode"
    echo "available=0"
    exit 0
}

DEV=$HM/device
[ -d "$DEV" ] || DEV=$(dirname "$HM")

sclk=$(awk '/\*/ { gsub(/[Mm][Hh]z/, "", $2); print $2; exit }' "$DEV/pp_dpm_sclk" 2>/dev/null)
sclkmax=$(awk '{ gsub(/[Mm][Hh]z/, "", $2); v = $2 + 0; if (v > m) m = v } END { print m + 0 }' "$DEV/pp_dpm_sclk" 2>/dev/null)
mclk=$(awk '/\*/ { gsub(/[Mm][Hh]z/, "", $2); print $2; exit }' "$DEV/pp_dpm_mclk" 2>/dev/null)
pwr=$(cut -d' ' -f1 "$HM/power1_input" 2>/dev/null)
temp=$(cut -d' ' -f1 "$HM/temp1_input" 2>/dev/null)
cap=$(cut -d' ' -f1 "$HM/power1_cap" 2>/dev/null)
cpu=$(cpu_temp_raw)

writable=0
[ -w "$HM/power1_cap" ] && writable=1

helper=$(command -v gpu-mode-set 2>/dev/null)

echo "mode=$mode"
echo "available=1"
echo "sclk=${sclk:--}"
[ "${sclkmax:-0}" -gt 0 ] && echo "sclkmax=$sclkmax" || echo "sclkmax=1450"
echo "mclk=${mclk:--}"
[ -n "$pwr" ] && echo "pwr=$((pwr / 1000000))" || echo "pwr=-"
[ -n "$temp" ] && echo "temp=$((temp / 1000))" || echo "temp=-"
[ -n "$cap" ] && echo "cap=$((cap / 1000000))" || echo "cap=-"
[ -n "$cpu" ] && echo "cputemp=$((cpu / 1000))" || echo "cputemp=-"
echo "writable=$writable"
echo "helper=$helper"
