# GPU Mode — KDE Plasma 6 widget for AMD GPUs

Switch the power mode of an AMD GPU (`amdgpu` driver) from the desktop or a
panel, without opening a terminal. The widget detects whether the GPU is a
**dedicated card** or an **integrated APU** and adapts the available modes to
what the hardware supports. It also shows the core clock on a speedometer,
board power (or memory clock), and GPU/CPU temperature rings.

| Desktop (integrated GPU) | Panel | Dedicated GPU (v1.1.0 layout) |
|---|---|---|
| ![integrated](screenshots/widget-igpu.png) | ![panel](screenshots/panel-igpu.png) | ![dedicated](screenshots/widget-perf.png) |

> Resumen en español al final del documento.

---

## Features

- **Automatic iGPU / dGPU detection** based on what the driver exposes, with
  a different set of modes for each kind.
- **Power caps that fit any card**: on dedicated GPUs the modes are computed
  from the card's own default, minimum and maximum power cap, not from fixed
  wattages.
- **Works on the desktop and in panels**: full widget on the desktop; in a
  panel, a compact icon with the GPU temperature that opens the full view.
- **Live readouts** every 2 seconds: core clock (speedometer scaled to the
  highest DPM state), power draw or memory clock, GPU and CPU temperature.
- **Temperature rings** that change color at 50 °C and 70 °C, with
  configurable colors per sensor.
- **Mode restored at login**: sysfs settings reset on reboot, so the widget
  re-applies your last choice when Plasma starts.
- **No root daemon**: a udev rule gives the `video` group write access to the
  two sysfs files involved. An optional `pkexec` helper is also supported.
- Spanish translation included.

## How detection works

| GPU kind | How it is detected | What a mode changes |
|---|---|---|
| Dedicated | the `amdgpu` hwmon has `power1_cap` | power cap (`power1_cap`) |
| Integrated (APU) | no `power1_cap` (Raven, Picasso, Renoir, Cezanne, Rembrandt, Phoenix…) | DPM performance level (`power_dpm_force_performance_level`) |

On hybrid laptops with both, the dedicated card is used. The widget header
shows which kind was detected.

## Modes

### Dedicated GPU

| Mode | Power cap | Use |
|---|---|---|
| Idle | 16 % of default | desktop, video; core stays near its lowest clock |
| Eco+ | 25 % of default | light work, very quiet |
| Eco | 60 % of default | everyday use, light games |
| Performance | default cap | stock behaviour |
| Maximum | maximum allowed by the VBIOS | heavy games |

Values are clamped to the card's `power1_cap_min` / `power1_cap_max`. For
example, an RX 580 (152 W default, 197 W max) gives 24 / 38 / 91 / 152 / 197 W.
Hover a mode button to see the exact wattage for your card.

### Integrated GPU (APU)

| Mode | DPM level | Use |
|---|---|---|
| Low | `low` | lowest clocks, least power and heat; good on battery |
| Auto | `auto` | the driver decides (kernel default) |
| High | `high` | highest clocks all the time |

Most APUs do not report power draw, so the widget shows the memory clock in
its place.

## Requirements

- KDE Plasma 6 (KDE Frameworks 6)
- Linux with the `amdgpu` kernel driver
- Write access to the sysfs file for your GPU kind, through the included udev
  rule (recommended) or, for dedicated cards only, a `gpu-mode-set` root
  helper called through `pkexec`

## Installation

### 1. Install the widget

From a release package:

```sh
kpackagetool6 -t Plasma/Applet -i dist/gpumode-1.2.1.plasmoid
# to update an existing install:
kpackagetool6 -t Plasma/Applet -u dist/gpumode-1.2.1.plasmoid
```

Or right click the desktop → **Add Widgets** → **Get New Widgets** →
**Install Widget From Local File** and pick the `.plasmoid` file.

### 2. Grant write access

```sh
sudo sh system/install-udev.sh
```

This installs `/etc/udev/rules.d/99-gpumode.rules`, which gives the `video`
group write access to `power1_cap` and `power_dpm_force_performance_level`,
and applies it right away. Make sure your user is in `video`:

```sh
id -nG | grep -qw video || sudo usermod -aG video "$USER"   # then log out and in
```

**Alternative for dedicated cards:** install a `gpu-mode-set` executable in
`PATH` that takes a mode name (`idle`, `eco2`, `eco`, `perf`, `max`). The
widget calls it with `pkexec` when it has no direct write access. In that
setup the mode is not restored at login, to avoid a password prompt every
time; restore it with a system service instead.

### 3. Add it

- **Desktop:** Add Widgets → **GPU Mode**.
- **Panel:** right click the panel → **Add Widgets** → **GPU Mode**. Click the
  icon to open the full view with the mode buttons.

## Usage

- Click a mode button to apply it. The active mode is highlighted and read
  back from the hardware, so it always matches the real state.
- If a change fails, the error is shown at the bottom of the widget.
- Without write access the buttons are disabled and the widget tells you
  which file needs the udev rule.
- The last mode is saved in `~/.config/gpumode/mode`.

## Configuration

Right click the widget → **Configure GPU Mode…**

- **In a panel:** show or hide the GPU temperature next to the icon.
- **Temperature colors:** cool (< 50 °C), warm (50–70 °C) and hot (≥ 70 °C),
  separately for GPU and CPU.

## Command line

The scripts that the widget uses can be run directly:

```sh
D=~/.local/share/plasma/plasmoids/io.github.leonides2.gpumode/contents/scripts
sh $D/gpumode-status.sh        # key=value status, read only
sh $D/gpumode-set.sh low       # integrated: low | auto | high
sh $D/gpumode-set.sh eco       # dedicated:  idle | eco2 | eco | perf | max
```

`gpumode-set.sh` exit codes: `1` invalid mode for this GPU, `2` no AMD GPU,
`3` no write access and no helper.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| "No AMD GPU found" | no `amdgpu` hwmon device; check `lsmod \| grep amdgpu` |
| Buttons disabled, "No write access…" | run `sudo sh system/install-udev.sh` and make sure you are in `video` |
| Power shows "Memory … MHz" | the GPU (usually an APU) does not report power |
| Mode shows "Custom" | the current cap or DPM level does not match any mode, e.g. set by another tool |
| Mode not kept after reboot | the widget restores it only with direct (udev) access |

## Project layout

```
pkg/io.github.leonides2.gpumode/   Plasma package (metadata, QML UI, scripts, icons)
  contents/scripts/            gpumode-lib.sh (detection), -status.sh, -set.sh
  contents/ui/                 main.qml, Gauge.qml, Donut.qml, configGeneral.qml
  contents/config/             config schema and settings page
po/                            translations (.po), compiled by build.sh
system/                        udev rule and its installer
dist/                          built .plasmoid / .tar.gz packages
build.sh                       compiles translations and builds dist/
```

Build the packages with `sh build.sh`.

## Uninstall

```sh
kpackagetool6 -t Plasma/Applet -r io.github.leonides2.gpumode
sudo rm /etc/udev/rules.d/99-gpumode.rules
rm -rf ~/.config/gpumode
```

## Changelog

### 1.2.1

- Fixed a bug that made `plasmashell` use more and more CPU the longer the
  session stayed open, slowing down the desktop.

### 1.2.0
- New plugin ID `io.github.leonides2.gpumode` for this fork. If you had the
  original widget installed, remove it and add this one again.
- Detects integrated vs dedicated GPUs; APUs get Low / Auto / High DPM modes.
- Power caps computed from each card's limits instead of fixed wattages.
- Panel support: compact icon with temperature that opens the full view.
- Mode buttons in the widget, with per-mode tooltips.
- Settings page registered (it did not show before); colors follow
  Apply/Cancel; new option for the panel temperature.
- Mode is read from the hardware; errors from a mode change are shown.
- Login restore never triggers a `pkexec` password prompt.
- udev rule also handles driver `bind` and any display-class device.

### 1.1.0
- Initial Plasma 6 release by diegodev9.

## Credits

GPU Mode was created by **[diegodev9](https://github.com/diegodev9/gpumode)**
(version 1.1.0: the original widget, power-cap modes, gauges, temperature
rings, udev rule and artwork). This repository is a fork maintained by
**[Leonides2](https://github.com/Leonides2)**, which adds integrated GPU
support, card-independent power caps, panel support and the other changes
listed in the changelog. See `AUTHORS` for details.

## License

GPL-3.0-or-later. See `COPYING`. This is a modified version of the original
work, distributed under the same license.

---

## Resumen en español

**GPU Mode** es un widget de KDE Plasma 6 para cambiar el modo de energía de
una GPU AMD desde el escritorio o un panel. Detecta si la GPU es
**dedicada** o **integrada** (APU) y ajusta los modos:

- **Dedicada:** Reposo, Eco+, Eco, Rendimiento y Máximo, como límites de
  potencia calculados a partir de los límites de cada tarjeta.
- **Integrada:** Bajo, Auto y Alto, mediante el nivel de rendimiento DPM.

Muestra la frecuencia del núcleo, el consumo (o la frecuencia de memoria en
APUs) y anillos de temperatura de GPU y CPU con colores configurables. En el
panel aparece como un icono con la temperatura; al hacer clic se abre la
vista completa.

Instalación rápida:

```sh
kpackagetool6 -t Plasma/Applet -i dist/gpumode-1.2.1.plasmoid
sudo sh system/install-udev.sh
```

Luego: Añadir widgets → **Modo GPU**, en el escritorio o en un panel.

Creado originalmente por [diegodev9](https://github.com/diegodev9/gpumode);
fork mantenido por [Leonides2](https://github.com/Leonides2). Licencia
GPL-3.0-or-later.
