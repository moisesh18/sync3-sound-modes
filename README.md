# Sound Modes

FMods mod for SYNC 3.

The right TUNE knob is almost useless for people who mostly use CarPlay/Android Auto. This mod gives it a new use: each turn changes the listening mode.

The modes are:

![Driver, Front, and All seats](images/modes.png)

- Driver: occupancy Driver, fade front, balance toward the driver seat.
- Front: occupancy Front, fade front, balance center.
- All seats: occupancy All Seats, fade center, balance center.

IMPORTANT: The original function of the right TUNE knob is removed. It no longer tunes the radio or moves through lists.

Each turn shows a seat icon in the center of the screen.

## Requirements

- SYNC 3.4.26057
- FMods Installer and FMods Tools 3.3 or newer
- Right TUNE knob

Tested on a Ford EcoSport 2018, 8" 1280x720px screen.

## Installation

Copy the contents of this repo, or the release zip, to the root of the USB. In the car, with ignition on, after SYNC has booted, plug in the USB and wait until it asks you to remove it.

## Uninstall

Run `SyncMyMod/uninstall.sh` from the USB, or restore the `.orig` files left by the installer.

## Changelog

### 1.3 - 2026-12-29

- Holding the voice button can open Siri again. The knob claim no longer resets key states while the button is held

### 1.2 - 2026-12-27

- Overlay no longer covers the screen, so CarPlay touch keeps working

### 1.1 - 2026-12-27

- Seat icons instead of text
- No notice on boot
- Icon centered

### 1.0 - 2026-12-27

- Initial release
