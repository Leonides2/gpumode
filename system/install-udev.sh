#!/bin/sh
# SPDX-FileCopyrightText: 2026 diegodev9 (original author)
# SPDX-FileCopyrightText: 2026 Leonides2
# SPDX-License-Identifier: GPL-3.0-or-later
# Install the udev rule that lets members of the "video" group change the
# AMD GPU power cap without root. Run with sudo.
set -e

DIR=$(dirname "$0")
RULE=/etc/udev/rules.d/99-gpumode.rules

[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }

install -m 644 "$DIR/99-gpumode.rules" "$RULE"
udevadm control --reload-rules
udevadm trigger --subsystem-match=hwmon
udevadm trigger --subsystem-match=pci

# Apply immediately, without waiting for the next boot.
for h in /sys/class/hwmon/hwmon*; do
    [ "$(cat "$h/name" 2>/dev/null)" = "amdgpu" ] || continue
    # APUs (e.g. Raven/Picasso) expose no power1_cap; skip them.
    [ -e "$h/power1_cap" ] || continue
    chgrp video "$h/power1_cap"
    chmod 0660 "$h/power1_cap"
done
for d in /sys/class/drm/card*/device; do
    f=$d/power_dpm_force_performance_level
    [ -e "$f" ] || continue
    chgrp video "$f"
    chmod 0660 "$f"
done

echo "installed $RULE"
echo "members of the video group can now change the GPU power cap"
