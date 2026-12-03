# Integración opcional con Niri

Esta integración es reversible y no modifica automáticamente `~/.config/niri/config.kdl`.

## Qué hace esta primera etapa

- Añade un lanzador que busca una ventana existente titulada `Switch Linux — HOME` y la enfoca mediante Niri IPC.
- Si HOME no está abierta, inicia el ejecutable instalado o, como alternativa, `~/switch-linux/build/switch-linux`.
- Incluye una regla para que la ventana HOME se abra a pantalla completa y no flotante.
- Incluye un atajo provisional `Super+Space` para volver a HOME.

## Instalación manual

Desde la raíz del repositorio:

```sh
install -Dm755 integrations/niri/switch-linux-home "$HOME/.local/bin/switch-linux-home"
```

Abre `integrations/niri/switch-linux.kdl` y copia sus bloques a tu configuración actual de Niri, fusionando el bloque `binds` con el que ya tienes. No pegues un segundo bloque `binds` si tu configuración no lo admite. Antes de recargar, valida con:

```sh
niri validate
```

La configuración de Niri no se edita ni se recarga automáticamente. Para revertirlo, elimina solamente la regla y el atajo que añadiste y borra `~/.local/bin/switch-linux-home`.

## Límites conocidos

- `Super+Space` es un atajo provisional; no equivale a pulsar Super por sí solo. El bind de modificador al soltar depende de la versión de Niri instalada.
- Esta etapa permite regresar a HOME y evita abrir instancias duplicadas. No convierte aplicaciones Wayland independientes en pestañas internas de Qt.
- El lanzamiento de aplicaciones sigue usando GIO. Hacer que cada aplicación lanzada desde HOME se abra a pantalla completa y gestionar el retorno conservando su estado requiere una siguiente etapa de coordinación de ventanas mediante Niri IPC.
- La regla incluida solo afecta a la ventana HOME; no fuerza a pantalla completa el resto de las ventanas de tu escritorio.

No se instala como sesión principal ni altera Niri/Noctalia.
