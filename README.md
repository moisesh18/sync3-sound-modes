# Sound Modes

Mod de FMods para SYNC 3. La perilla TUNE derecha deja de sintonizar y de recorrer listas. Cada giro cambia el modo de escucha y muestra un icono de asientos en el centro de la pantalla, sin texto.

Giro a la derecha: Driver → Front → All seats.  
Giro a la izquierda: el orden inverso.

- Driver: occupancy Driver, fade adelante, balance hacia el asiento del conductor.
- Front: occupancy Front, fade adelante, balance al centro.
- All seats: occupancy All Seats, fade al centro, balance al centro.

Al arrancar se reaplica el último modo y no aparece el icono. La radio se cambia con Buscar y presets. Las listas se mueven con el dedo. Volumen, mute y Home no cambian.

## Requisitos

- SYNC 3.4.26057
- FMods Installer y FMods Tools 3.3 o superior
- Perilla TUNE derecha

Probado en Ford EcoSport 2018, pantalla 8" 800x480.

## Instalación

Copia el contenido de este repo, o `Sound_Modes_v1.1.zip`, a la raíz de la USB de FMods. En el coche, con SYNC ya arrancado, conecta la USB y espera a que pida retirarla.

`master.patch` es para un `Root.qml` de serie. `master_ecosport.patch` es para un `Root.qml` que ya tiene el hook `ecosportmod`.

## Desinstalación

Ejecuta `SyncMyMod/uninstall.sh` desde la USB, o restaura los `.orig` que deja el instalador.

## Publicación

El post y los pasos para FMods están en [PUBLISH.md](PUBLISH.md).

## Changelog

### 1.1 - 2026-12-27
- Iconos de asientos, sin texto
- Sin aviso al arrancar
- Icono centrado
- El balance de Driver sigue el lado del volante

### 1.0 - 2026-12-27
- Primera versión
