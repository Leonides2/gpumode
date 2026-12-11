#!/bin/sh
# SPDX-FileCopyrightText: 2026 diegodev9 (original author)
# SPDX-FileCopyrightText: 2026 Leonides2
# SPDX-License-Identifier: GPL-3.0-or-later
# gpumode-set.sh <mode>
#
# Dedicated GPU (power1_cap present):  idle | eco2 | eco | perf | max
#   1. Direct sysfs write when the udev rule made power1_cap writable.
#   2. Fallback to the distro helper "gpu-mode-set" through pkexec.
# Integrated GPU (APU, no power1_cap): low | auto | high
#   Direct write to power_dpm_force_performance_level (udev rule).
#
# Exit codes: 1 invalid mode, 2 no amdgpu device, 3 no permission/helper.

set -eu

. "$(dirname "$0")/gpumode-lib.sh"

MODE="${1:-}"

gpumode_detect || { echo "gpumode: no amdgpu device found" >&2; exit 2; }
gpumode_valid_mode "$MODE" || {
    echo "gpumode: invalid mode '$MODE' for $GM_KIND GPU (valid: $(gpumode_modes))" >&2
    exit 1
}

save_mode() {
    cfg=$(gpumode_cfg_file)
    mkdir -p "$(dirname "$cfg")"
    printf '%s\n' "$MODE" > "$cfg"
}

if [ "$GM_KIND" = dedicated ]; then
    CAP=$(gpumode_cap_for "$MODE")
    if [ -w "$GM_HM/power1_cap" ]; then
        { printf 'auto\n' > "$GM_LEVEL"; } 2>/dev/null || true
        printf '%s\n' "$CAP" > "$GM_HM/power1_cap"
        save_mode
        echo "gpumode: $MODE cap=$((CAP / 1000000))W (direct)"
        exit 0
    fi
    if command -v gpu-mode-set >/dev/null 2>&1; then
        pkexec gpu-mode-set "$MODE"
        save_mode
        echo "gpumode: $MODE (helper)"
        exit 0
    fi
    echo "gpumode: no write access to power1_cap and no gpu-mode-set helper" >&2
    exit 3
fi

if [ -w "$GM_LEVEL" ]; then
    printf '%s\n' "$MODE" > "$GM_LEVEL"
    save_mode
    echo "gpumode: $MODE (dpm level)"
    exit 0
fi

echo "gpumode: no write access to $GM_LEVEL (run system/install-udev.sh)" >&2
exit 3
