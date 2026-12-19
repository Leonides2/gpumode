# Ficha para store.kde.org

## Datos del producto

- **Título:** GPU Mode
- **Categoría:** Plasma Addons → Plasma 6 Applets
- **Licencia:** GPL-3.0-or-later
- **Versión:** 1.2.1
- **Archivo:** `dist/gpumode-1.2.1.tar.gz`
- **Icono:** `icon.png` (256x256)
- **Capturas:** `screenshots/widget-igpu.png`, `screenshots/panel-igpu.png`, `screenshots/widget-perf.png`
- **Enlace al código:** https://github.com/Leonides2/gpumode
- **Proyecto original:** https://github.com/diegodev9/gpumode

## Descripción corta (EN)

Switch AMD GPU power modes from the desktop or a panel. Adapts to dedicated cards and integrated APUs.

## Descripción corta (ES)

Cambia el modo de energía de tu GPU AMD desde el escritorio o un panel. Se adapta a tarjetas dedicadas y APUs integradas.

## Descripción larga (EN + ES)

```
GPU Mode is a Plasma 6 widget to switch the power mode of an AMD GPU (amdgpu driver) without opening a terminal. It detects whether your GPU is a dedicated card or an integrated APU and offers the modes that your hardware supports.

MODES
- Dedicated GPU: Idle, Eco+, Eco, Performance and Maximum. They are power caps computed from your card's own default, minimum and maximum limits, so they fit any board. Hover a button to see the exact wattage.
- Integrated GPU (APU): Low, Auto and High, using the driver's DPM performance level. Low is useful on battery.

FEATURES
- Desktop and panel: full widget on the desktop; in a panel, a compact icon with the GPU temperature that opens the full view.
- Live readouts every 2 seconds: core clock speedometer, power draw (or memory clock on APUs), GPU and CPU temperature rings.
- Ring colors change at 50 °C and 70 °C and are configurable per sensor.
- The active mode is read back from the hardware and restored at login.
- Clear error messages when a mode cannot be applied.
- No background daemon. English and Spanish.

REQUIRED: PERMISSION SETUP
The widget writes to two sysfs files, which are owned by root by default. Without this step the mode buttons stay disabled. Download the repository and run once:

  sudo sh system/install-udev.sh

This installs a udev rule that gives the "video" group write access to power1_cap and power_dpm_force_performance_level. Your user must be in the video group. Details: https://github.com/Leonides2/gpumode

REQUIREMENTS
- KDE Plasma 6
- Linux with the amdgpu driver (AMD Radeon GPUs and Ryzen APUs)

Tested on a Radeon RX 580 (Polaris 10) and a Radeon Vega APU (Picasso).

CREDITS AND LICENSE
GPU Mode was originally created by diegodev9 (https://github.com/diegodev9/gpumode). This version is a fork maintained by Leonides2 that adds integrated GPU support, card-independent power caps, panel support and other improvements. Released under the GNU GPL v3 or later; source code at https://github.com/Leonides2/gpumode.

----------

GPU Mode es un widget de Plasma 6 para cambiar el modo de energía de una GPU AMD (driver amdgpu) sin abrir una terminal. Detecta si tu GPU es una tarjeta dedicada o una APU integrada y ofrece los modos que admite tu hardware.

MODOS
- GPU dedicada: Reposo, Eco+, Eco, Rendimiento y Máximo. Son límites de potencia calculados con los límites de tu propia tarjeta, así que sirven para cualquier modelo. Pasa el ratón sobre un botón para ver los vatios exactos.
- GPU integrada (APU): Bajo, Auto y Alto, mediante el nivel de rendimiento DPM del driver. Bajo es útil con batería.

FUNCIONES
- Escritorio y panel: widget completo en el escritorio; en un panel, un icono con la temperatura de la GPU que abre la vista completa.
- Datos en vivo cada 2 segundos: tacómetro de frecuencia, consumo (o frecuencia de memoria en APUs) y anillos de temperatura de GPU y CPU.
- Los anillos cambian de color a 50 °C y 70 °C, con colores configurables.
- El modo activo se lee del hardware y se restaura al iniciar sesión.
- Mensajes de error claros si un modo no se puede aplicar.
- Sin servicios en segundo plano. En español e inglés.

NECESARIO: CONFIGURAR PERMISOS
El widget escribe en dos archivos de sysfs que por defecto pertenecen a root. Sin este paso los botones quedan desactivados. Descarga el repositorio y ejecuta una vez:

  sudo sh system/install-udev.sh

Esto instala una regla udev que da al grupo "video" permiso de escritura sobre power1_cap y power_dpm_force_performance_level. Tu usuario debe estar en el grupo video. Detalles: https://github.com/Leonides2/gpumode

REQUISITOS
- KDE Plasma 6
- Linux con el driver amdgpu (GPUs AMD Radeon y APUs Ryzen)

Probado en una Radeon RX 580 (Polaris 10) y en una APU Radeon Vega (Picasso).

CRÉDITOS Y LICENCIA
GPU Mode fue creado originalmente por diegodev9 (https://github.com/diegodev9/gpumode). Esta versión es un fork mantenido por Leonides2 que añade soporte para GPUs integradas, límites de potencia independientes del modelo, soporte para paneles y otras mejoras. Publicado bajo la GNU GPL v3 o posterior; código fuente en https://github.com/Leonides2/gpumode.
```

## Changelog para la tienda (1.2.1)

```
1.2.1 — Fixed a bug that made plasmashell use more and more CPU the longer
the session stayed open, slowing down the desktop. Updating is recommended.
Restart Plasma or log out and back in after updating.
```

## Changelog para la tienda (1.2.0)

```
1.2.0 — first release of this fork (new plugin ID io.github.leonides2.gpumode)
- Integrated GPU (APU) support with Low / Auto / High DPM modes
- Power caps computed from each card's limits
- Panel support
- Mode buttons with tooltips
- Settings page fixed; option to show the temperature in the panel
- Error messages when a mode cannot be applied
Based on GPU Mode 1.1.0 by diegodev9.
```
