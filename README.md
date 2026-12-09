# Snapmaker U1 Toolhead Wear Tracker

Tracks per-toolhead filament usage, dock swaps, and heated hours on the **Snapmaker U1**, bound directly to each physical toolhead's STM32 microcontroller hardware ID so stats follow the toolhead even if you move it between bays (`T0`–`T3`).

## Features
- **Hardware-ID Bound Tracking:** Ties filament usage, dock swaps, and active/heated time to each toolhead's unique STM32 serial ID.
- **Flexible Wear Scoring:** Switch between **Filament** (`1 pt / 100 m`), **Dock Swaps** (`1 pt / 100 swaps`), or **Hybrid** (`50/50`) scoring modes.
- **4-Tier Visual Ranking:** Ranks toolheads from `Lowest Wear` to `Highest Wear` to help balance wear across single-color prints.
- **Safe Reset & Backup/Restore:** Includes a hardware-ID-verified reset warning modal plus one-click JSON Backup & Restore.
- **Fluidd & Mainsail Support:** Works on both **paxx12 Extended Firmware** (integrates into *Firmware Config*) and **stock Snapmaker U1 firmware** (with SSH enabled).

## Installation (via SSH)

    mkdir -p /oem/printer_data/mods
    cd /oem/printer_data/mods
    git clone [https://github.com/YOUR_USERNAME/snapmaker-u1-toolhead-wear.git](https://github.com/YOUR_USERNAME/snapmaker-u1-toolhead-wear.git)
    sh /oem/printer_data/mods/snapmaker-u1-toolhead-wear/install.sh

Then open `http://<printer-ip>/toolhead-wear/` in your browser.

## Optional: Moonraker Update Manager

Add this to `/oem/printer_data/config/moonraker.conf` to update directly from Mainsail or Fluidd:

    [update_manager toolhead_wear]
    type: git_repo
    path: /oem/printer_data/mods/snapmaker-u1-toolhead-wear
    origin: [https://github.com/YOUR_USERNAME/snapmaker-u1-toolhead-wear.git](https://github.com/YOUR_USERNAME/snapmaker-u1-toolhead-wear.git)
    primary_branch: main
    install_script: install.sh
    managed_services: toolhead-wear

## Uninstall

    sh /oem/printer_data/mods/snapmaker-u1-toolhead-wear/uninstall.sh

*(Your saved history in `/oem/printer_data/config/persistent/toolhead_wear.json` is preserved automatically.)*
