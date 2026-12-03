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

## Controles y comportamiento

- HOME se inicia como cliente de la sesión Labwc.
- Las ventanas normales de aplicaciones se solicitan en pantalla completa.
- Las aplicaciones iniciadas desde HOME deben abrirse dentro de esta sesión, no como ventanas administradas por Niri.
- `Ctrl+Alt+Shift+Escape` cierra la sesión Labwc de prueba.
- Al cerrar HOME, Labwc termina también por usar su opción de cliente de sesión.

## Límites de esta prueba

Esto valida el arranque de una sesión Wayland separada y el traspaso de aplicaciones al compositor de esa sesión. Todavía no implementa el retorno a HOME, el menú rápido, la gestión de aplicaciones en segundo plano ni el selector de aplicaciones de Switch Linux. Esas funciones requieren coordinación explícita entre el shell y el compositor.

No ejecutes todavía esta prueba como sesión principal ni la registres en un gestor de inicio de sesión.
