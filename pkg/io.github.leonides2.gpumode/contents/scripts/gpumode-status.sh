#!/bin/sh
# SPDX-FileCopyrightText: 2026 diegodev9 (original author)
# SPDX-FileCopyrightText: 2026 Leonides2
# SPDX-License-Identifier: GPL-3.0-or-later
# gpumode-status.sh - read-only status source for the GPU Mode applet.
# Prints key=value lines. Never writes anything.

. "$(dirname "$0")/gpumode-lib.sh"

cpu_temp_raw() {
    for h in /sys/class/hwmon/hwmon*; do
        [ -r "$h/name" ] || continue
        case "$(cat "$h/name" 2>/dev/null)" in
            k10temp|coretemp|zenpower) cat "$h/temp1_input" 2>/dev/null; return 0 ;;
        esac
    done
    return 1
}

num() {
    v=$(cut -d' ' -f1 "$1" 2>/dev/null)
    case "$v" in
        ''|*[!0-9]*) return 1 ;;
        *) echo "$v" ;;
    esac
}

cpu=$(cpu_temp_raw)
[ -n "$cpu" ] && cputemp=$((cpu / 1000)) || cputemp=-

saved=""
cfg=$(gpumode_cfg_file)
[ -r "$cfg" ] && saved=$(tr -d '[:space:]' < "$cfg")
if [ -z "$saved" ] && [ -r /etc/gpu-mode.conf ]; then
    # Compatibility with the system-wide helper install.
    saved=$(tr -d '[:space:]' < /etc/gpu-mode.conf)
fi

gpumode_detect || {
    echo "available=0"
    echo "mode=unknown"
    echo "cputemp=$cputemp"
    exit 0
}

gpumode_valid_mode "$saved" || saved=""

# Clocks: the hwmon sensor is exact; pp_dpm_* gives the active DPM state.
sclk=""
if [ "$(cat "$GM_HM/freq1_label" 2>/dev/null)" = "sclk" ] && f=$(num "$GM_HM/freq1_input"); then
    sclk=$((f / 1000000))
fi
[ -n "$sclk" ] || sclk=$(awk '/\*/ { gsub(/[Mm][Hh]z/, "", $2); print $2; exit }' "$GM_DEV/pp_dpm_sclk" 2>/dev/null)
sclkmax=$(awk '{ gsub(/[Mm][Hh]z/, "", $2); v = $2 + 0; if (v > m) m = v } END { print m + 0 }' "$GM_DEV/pp_dpm_sclk" 2>/dev/null)
mclk=$(awk '/\*/ { gsub(/[Mm][Hh]z/, "", $2); print $2; exit }' "$GM_DEV/pp_dpm_mclk" 2>/dev/null)

pwr=$(num "$GM_HM/power1_input") || pwr=$(num "$GM_HM/power1_average") || pwr=""
temp=$(num "$GM_HM/temp1_input") || temp=""
level=$(tr -d '[:space:]' < "$GM_LEVEL" 2>/dev/null)

helper=""
writable=0
if [ "$GM_KIND" = dedicated ]; then
    cap=$(num "$GM_HM/power1_cap") || cap=""
    [ -w "$GM_HM/power1_cap" ] && writable=1
    helper=$(command -v gpu-mode-set 2>/dev/null)
    # The live cap decides the mode; the saved name only breaks ties
    # (e.g. when an external helper uses its own wattages).
    mode=""
    for m in $GM_CAP_MODES; do
        c=$(gpumode_cap_for "$m")
        echo "cap_$m=$((c / 1000000))"
        [ -n "$cap" ] && [ "$c" -eq "$cap" ] && [ -z "$mode" ] && mode=$m
    done
    [ -n "$saved" ] && [ -n "$cap" ] && [ "$(gpumode_cap_for "$saved")" -eq "$cap" ] && mode=$saved
    [ -n "$mode" ] || mode=${saved:-custom}
else
    cap=""
    [ -w "$GM_LEVEL" ] && writable=1
    mode=${level:-unknown}
    gpumode_valid_mode "$mode" || mode=custom
fi

echo "available=1"
echo "kind=$GM_KIND"
echo "modes=$(gpumode_modes)"
echo "mode=$mode"
echo "saved=$saved"
echo "level=${level:--}"
echo "sclk=${sclk:--}"
[ "${sclkmax:-0}" -gt 0 ] && echo "sclkmax=$sclkmax" || echo "sclkmax=1450"
echo "mclk=${mclk:--}"
[ -n "$pwr" ] && echo "pwr=$((pwr / 1000000))" || echo "pwr=-"
[ -n "$temp" ] && echo "temp=$((temp / 1000))" || echo "temp=-"
[ -n "$cap" ] && echo "cap=$((cap / 1000000))" || echo "cap=-"
echo "cputemp=$cputemp"
echo "writable=$writable"
echo "helper=$helper"
