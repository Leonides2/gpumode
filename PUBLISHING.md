# Publicar en KDE Store

"Obtener nuevos widgets" de Plasma lee de store.kde.org. No hay registro aparte.

## 1. Cuenta

Crear cuenta en https://store.kde.org y confirmar el correo.

## 2. Nuevo producto

1. Botón **Add Product**.
2. Tipo: **Plasma Addons** → **Plasma 6 Applets**.
3. Completar con `STORE.md` (título, descripciones, licencia GPL-3.0-or-later).
4. Subir `dist/gpumode-1.2.0.tar.gz` como archivo del producto.
5. Subir `icon.png` como imagen principal.
6. Subir `screenshots/widget-idle.png` y `screenshots/widget-perf.png`.
7. Publicar.

Tras la publicación, el widget aparece en **Agregar widgets → Obtener nuevos
widgets** buscando "GPU Mode".

## 3. Verificar el paquete antes de subir

```sh
mkdir -p /tmp/gpumode-test
tar -C /tmp/gpumode-test -xzf dist/gpumode-1.2.0.tar.gz
ls /tmp/gpumode-test          # metadata.json, contents/
sh /tmp/gpumode-test/contents/scripts/gpumode-status.sh
```

Instalación local sin tienda:

```sh
cp -r pkg/io.github.diego.gpumode ~/.local/share/plasma/plasmoids/
systemctl --user restart plasma-plasmashell
```

## 4. Permisos que debe explicar la ficha

El widget necesita escritura en `power1_cap`. Dos caminos:

- `system/install-udev.sh` (recomendado): regla udev que da escritura al grupo
  `video`, sin root y sin helper.
- Helper `gpu-mode-set` en `PATH`, invocado con `pkexec` (paquete aparte).

Sin ninguno de los dos, el widget muestra `SIN PERMISO` y desactiva el menú.
Eso es intencional: no falla en silencio.

## 5. Actualizaciones

Subir nueva versión al mismo producto y aumentar `Version` en
`pkg/io.github.diego.gpumode/metadata.json` antes de correr `./build.sh`.
