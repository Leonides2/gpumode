# SPDX-FileCopyrightText: 2026 diegodev9 (original author)
# SPDX-FileCopyrightText: 2026 Leonides2
# SPDX-License-Identifier: GPL-3.0-or-later
# shellcheck shell=sh
# Shared helpers for the GPU Mode scripts. Sourced, never executed.
#
# The GPU kind is decided by what the driver exposes:
#   dedicated  - amdgpu hwmon with power1_cap: modes are power caps.
#   integrated - no power1_cap (APUs such as Raven/Picasso/Renoir):
#                modes are DPM performance levels (low/auto/high).
# When several amdgpu devices exist (hybrid laptops) the one with a
# power cap, i.e. the dedicated card, is preferred.

GM_CAP_MODES="idle eco2 eco perf max"
GM_LEVEL_MODES="low auto high"

# Sets GM_HM (hwmon dir), GM_DEV (device dir), GM_KIND, GM_LEVEL (DPM level file).
gpumode_detect() {
    GM_HM=""
    GM_DEV=""
    GM_KIND=""
    _first=""
    for _h in "${GM_HWMON_ROOT:-/sys/class/hwmon}"/hwmon*; do
        [ -r "$_h/name" ] || continue
        [ "$(cat "$_h/name" 2>/dev/null)" = "amdgpu" ] || continue
        if [ -e "$_h/power1_cap" ]; then
            GM_HM=$_h
            break
        fi
        [ -n "$_first" ] || _first=$_h
    done
    [ -n "$GM_HM" ] || GM_HM=$_first
    [ -n "$GM_HM" ] || return 1

    GM_DEV=$GM_HM/device
    [ -d "$GM_DEV" ] || GM_DEV=$(dirname "$GM_HM")
    GM_LEVEL=$GM_DEV/power_dpm_force_performance_level

    if [ -e "$GM_HM/power1_cap" ]; then
        GM_KIND=dedicated
    else
        GM_KIND=integrated
    fi
    return 0
}

gpumode_modes() {
    if [ "$GM_KIND" = dedicated ]; then
        echo "$GM_CAP_MODES"
    else
        echo "$GM_LEVEL_MODES"
    fi
}

gpumode_valid_mode() {
    for _m in $(gpumode_modes); do
        [ "$_m" = "$1" ] && return 0
    done
    return 1
}

_gm_read() {
    _v=$(cut -d' ' -f1 "$1" 2>/dev/null)
    case "$_v" in
        ''|*[!0-9]*) echo 0 ;;
        *) echo "$_v" ;;
    esac
}

# Power cap for a mode, in microwatts, derived from the card's own limits
# so it works on any board, not only the one it was written for.
gpumode_cap_for() {
    _min=$(_gm_read "$GM_HM/power1_cap_min")
    _max=$(_gm_read "$GM_HM/power1_cap_max")
    _def=$(_gm_read "$GM_HM/power1_cap_default")
    [ "$_def" -gt 0 ] || _def=$_max
    [ "$_def" -gt 0 ] || _def=$(_gm_read "$GM_HM/power1_cap")
    [ "$_max" -gt 0 ] || _max=$_def
    case "$1" in
        idle) _c=$((_def * 16 / 100)) ;;
        eco2) _c=$((_def * 25 / 100)) ;;
        eco)  _c=$((_def * 60 / 100)) ;;
        perf) _c=$_def ;;
        max)  _c=$_max ;;
        *) return 1 ;;
    esac
    [ "$_c" -ge "$_min" ] || _c=$_min
    [ "$_c" -le "$_max" ] || _c=$_max
    echo "$_c"
}

gpumode_cfg_file() {
    echo "${XDG_CONFIG_HOME:-$HOME/.config}/gpumode/mode"
}
