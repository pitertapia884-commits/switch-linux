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

## Controles provisionales

- HOME se inicia como cliente de la sesión Labwc.
- Las ventanas normales de aplicaciones se solicitan en pantalla completa.
- `Super+C` solicita el cierre normal de la aplicación enfocada. La regla comprueba el título `Switch Linux — HOME` y evita cerrar el shell/la sesión.
- `Alt+Tab` y `Alt+Shift+Tab` usan temporalmente el selector de ventanas integrado de Labwc. Se usan Alt en la prueba anidada porque el compositor anfitrión Niri puede interceptar combinaciones con Super antes de que lleguen a Labwc. En la sesión independiente definitiva se podrá reservar Super para Switch Linux.
- `Ctrl+Alt+Shift+Escape` cierra la sesión Labwc de prueba.
- Al cerrar HOME, Labwc termina también por usar su opción de cliente de sesión.

## Límites de esta prueba

La pulsación breve de Super para volver a HOME y la pulsación sostenida para abrir el menú rápido todavía no están implementadas. Tampoco existe aún el selector de aplicaciones con la interfaz propia de Switch Linux ni una capa de menú rápido integrada sobre la aplicación actual.

Labwc no ofrece una IPC propia para que el shell controle directamente el foco; la coordinación debe hacerse mediante protocolos Wayland compatibles. La detección de pulsación sostenida también requiere distinguir de forma fiable los eventos de teclado a nivel de sesión. No se debe sustituir esto por un ciclo ciego de ventanas.

No ejecutes todavía esta prueba como sesión principal ni la registres en un gestor de inicio de sesión.
