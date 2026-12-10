# GPU Mode — Plasma 6 applet

Switch the power cap of an AMD GPU from the desktop. Shows the current mode
with a per-mode icon, a speedometer for the core clock, the board power and two
temperature rings for GPU and CPU.

Built for Polaris/amdgpu cards (tested on an RX 580), but works on any amdgpu
card that exposes `power1_cap` in hwmon.

## Modes

| Mode | Power cap | Notes |
|------|-----------|-------|
| eco  | 90 W  | normal use |
| eco2 | 38 W  | core clock stays around 300–500 MHz |
| idle | 25 W  | core clock stays at 300 MHz |
| perf | 152 W | board default |
| max  | 197 W | VBIOS limit |

## Requirements

- Plasma 6 (KDE Frameworks 6)
- `amdgpu` kernel driver with `power1_cap` exposed
- Write access to `power1_cap`: either the udev rule below or the optional
  `gpu-mode-set` root helper

## Install

1. Plasma → right click on desktop/panel → **Add Widgets** → **Get New
   Widgets** → search "GPU Mode" (after it is published), or install the
   tarball with **Install Widget From Local File**.
2. Grant write access, one of:

   **Option A (recommended, no helper):**
   ```sh
   sudo sh system/install-udev.sh
   ```
   This installs `/etc/udev/rules.d/99-gpumode.rules` and gives the `video`
   group write access to the power cap. Log out and back in if your user was
   not in `video` before.

   **Option B (root helper):** install a `gpu-mode-set` binary in `PATH` that
   accepts a mode name. The applet will call it with `pkexec`.

3. Click the widget and pick a mode. The selection is saved in
   `~/.config/gpumode/mode` and re-applied at login.

## Features

- Pie/ring charts for GPU and CPU temperature.
- Per-mode icon: leafy tree (idle), sparse tree (eco+), bare tree (eco),
  small flame (performance), big flame (max).
- Configurable ring colors for cold, warm and hot temperatures, per sensor:
  right click the widget -> **Configure GPU Mode…**
- Colors switch at 50 °C and 70 °C.
- Speedometer needle scales with the highest DPM clock reported by the GPU.

## Screenshots

![idle](screenshots/widget-idle.png)
![perf](screenshots/widget-perf.png)

## Notes

- Without udev permissions nor helper the widget shows `SIN PERMISO` and the
  menu entries are disabled.
- Reboots reset `power1_cap`; the applet re-applies the saved mode when
  Plasma starts.
- Power readings come from `power1_input`, which on some boards is smoothed
  and does not track short spikes.

## Uninstall

```sh
rm /etc/udev/rules.d/99-gpumode.rules
rm -rf ~/.config/gpumode
```

and remove the widget from Plasma.

## License

GPL-3.0-or-later. See `COPYING`.
