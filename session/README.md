# Sesión independiente de prueba

Esta etapa ejecuta Switch Linux como cliente principal de una sesión Wayland separada, usando Labwc como compositor anfitrión provisional.

No es una integración con Niri. No modifica la configuración de Niri o Noctalia, no instala binds ni scripts en esos entornos y no registra todavía una sesión de inicio de sesión permanente.

## Preparación

En Arch Linux:

```sh
sudo pacman -S --needed labwc
```

Compila el proyecto desde la raíz del repositorio:

```sh
cmake --build build
```

## Prueba anidada (recomendada)

Desde una terminal abierta en Niri:

```sh
sh scripts/run-session
```

Labwc detecta que ya existe una sesión Wayland y se ejecuta de forma anidada, en una ventana independiente. Así se puede comprobar la separación sin cerrar la sesión actual.

La configuración de prueba está dentro del repositorio, en `session/labwc/`; no se escribe en `~/.config/labwc`.

## Controles acordados

- **Pulsar Super:** volver a HOME.
- **Mantener Super:** abrir el menú rápido compacto a la derecha y conservar la aplicación actual detrás.
- **Super+C:** solicitar el cierre normal de la aplicación enfocada. La regla comprueba el título `Switch Linux — HOME` y evita cerrar el shell/la sesión.
- **Ctrl+Alt+Shift+Escape:** cerrar la sesión Labwc de prueba.

Los controles de pulsación corta y mantenida de Super todavía no están implementados. No se sustituyen por Alt+Tab, Super+Tab ni ciclos genéricos de ventanas.

## Límites de esta prueba

Labwc permite ejecutar una acción al soltar una tecla modificadora, pero esa opción por sí sola no distingue una pulsación corta de una mantenida. La implementación correcta necesita detectar la duración de Super a nivel de sesión y coordinar el foco de HOME con el compositor. El menú rápido, además, debe integrarse como una superficie del escritorio y no como una ventana flotante convencional.

No ejecutes todavía esta prueba como sesión principal ni la registres en un gestor de inicio de sesión.
