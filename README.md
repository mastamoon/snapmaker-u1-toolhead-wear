# Snapmaker U1 Toolhead Wear Tracker

Tracks per-toolhead filament usage and dock swaps on the **Snapmaker U1**, bound directly to each physical toolhead's STM32 microcontroller hardware ID so stats follow the toolhead even if you move it between bays (`T0`–`T3`).

![Toolhead Wear Tracker UI](docs/screenshot.png)

## Features
- **Hardware-ID Bound Tracking:** Ties filament usage and dock swaps to each toolhead's unique STM32 serial ID.
- **Flexible Wear Scoring:** Switch between **Filament** (`1 pt / 100 m`), **Dock Swaps** (`1 pt / 100 swaps`), or **Hybrid** (`50/50`) scoring modes.
- **4-Tier Visual Ranking:** Ranks toolheads from `Lowest Wear` to `Highest Wear` to help balance wear across single-color prints.
- **Safe Reset & Backup/Restore:** Includes a hardware-ID-verified reset warning modal plus one-click JSON Backup & Restore.
- **Fluidd & Mainsail Support:** Works on both **paxx12 Extended Firmware** (integrates into *Firmware Config*) and **stock Snapmaker U1 firmware** (with SSH enabled).

## Installation (via SSH)

```sh
mkdir -p /oem/printer_data/mods
cd /oem/printer_data/mods
git clone https://github.com/mastamoon/snapmaker-u1-toolhead-wear.git
sh /oem/printer_data/mods/snapmaker-u1-toolhead-wear/install.sh
```

Then open `http://<printer-ip>/toolhead-wear/` in your browser.

## Moonraker Update Manager

`install.sh` automatically registers `toolhead_wear` in `/oem/printer_data/config/moonraker.conf` using Moonraker's `zip` updater so you can install future releases directly from **Machine → Update Manager** in Mainsail or Fluidd:

```ini
[update_manager]
enable_system_updates: False

[update_manager toolhead_wear]
type: zip
channel: stable
repo: mastamoon/snapmaker-u1-toolhead-wear
path: /usr/local/toolhead-wear
is_system_service: False
```

## Uninstall

```sh
sh /oem/printer_data/mods/snapmaker-u1-toolhead-wear/uninstall.sh
```

*(Your saved history in `/oem/printer_data/config/persistent/toolhead_wear.json` is preserved automatically.)*
