# Ficha para store.kde.org

## Datos del producto

- **Título:** GPU Mode
- **Categoría:** Plasma 6 Applets (o System)
- **Licencia:** GPL-3.0-or-later
- **Versión:** 1.2.0
- **Archivo:** `dist/gpumode-1.2.0.tar.gz`
- **Icono:** `icon.png` (256x256)
- **Capturas:** `screenshots/widget-igpu.png`, `screenshots/panel-igpu.png`, `screenshots/widget-idle.png`, `screenshots/widget-perf.png`

## Descripción corta (ES)

Cambia el modo de energía de GPUs AMD, dedicadas o integradas, desde el escritorio o un panel, con anillos de temperatura y tacómetro de frecuencia.

## Descripción corta (EN)

Switch AMD GPU power modes, dedicated or integrated, from the desktop or a panel, with temperature rings and a clock speedometer.

## Descripción larga (ES)

GPU Mode agrega un widget de Plasma 6 para manejar el límite de potencia de una GPU AMD (amdgpu) sin abrir una terminal. Muestra el modo activo con un icono por perfil, un tacómetro con la frecuencia del núcleo, el consumo de la placa y dos anillos de temperatura para GPU y CPU. Los colores de los anillos se configuran por rango (< 50 °C, 50–70 °C, ≥ 70 °C) con clic derecho → Configurar.

Detecta si la GPU es dedicada o integrada. En tarjetas dedicadas ofrece cinco límites de potencia (reposo, eco+, eco, rendimiento y máximo) calculados con los límites de cada tarjeta. En APUs ofrece los niveles DPM bajo, auto y alto. Funciona en el escritorio y en paneles. La selección se guarda y se vuelve a aplicar al iniciar sesión.

Requisitos:
- Plasma 6 y kernel con el driver amdgpu.
- Permiso de escritura sobre power1_cap (dedicadas) o power_dpm_force_performance_level (integradas), mediante la regla udev incluida (grupo video). En dedicadas también sirve el helper gpu-mode-set con pkexec.

Probado en una Radeon RX 580 (Polaris 10) sobre Debian 13 y en una APU Radeon Vega (Picasso) sobre Fedora.

## Descripción larga (EN)

GPU Mode adds a Plasma 6 widget to control the power limit of an AMD GPU (amdgpu) without opening a terminal. It shows the active mode with a per-profile icon, a speedometer for the core clock, the board power and two temperature rings for GPU and CPU. Ring colors are configurable per range (< 50 °C, 50–70 °C, ≥ 70 °C) from the right-click → Configure dialog.

It detects whether the GPU is dedicated or integrated. Dedicated cards get five power caps (idle, eco+, eco, performance, max) computed from each card's limits; APUs get the low, auto and high DPM levels. Works on the desktop and in panels. The choice is saved and re-applied at login.

Requirements:
- Plasma 6 and a kernel with the amdgpu driver.
- Write access to power1_cap (dedicated) or power_dpm_force_performance_level (integrated) through the included udev rule (video group). Dedicated cards can also use the gpu-mode-set helper via pkexec.

Tested on a Radeon RX 580 (Polaris 10) with Debian 13 and a Radeon Vega APU (Picasso) with Fedora.
