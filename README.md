# Snapmaker U1 Toolhead Wear Tracker

Tracks per-toolhead filament usage and dock swaps on the **Snapmaker U1**, bound directly to each physical toolhead's STM32 microcontroller hardware ID so stats follow the toolhead even if you move it between bays (`T0`–`T3`).

![Toolhead Wear Tracker UI](docs/screenshot.png)

## Features
- **Hardware-ID Bound Tracking:** Ties cumulative filament extruded and dock swaps to each physical toolhead's unique STM32 serial ID (`ID`), rather than the bay slot. Moving a toolhead to another dock moves its history with it.
- **Smart Single-Color Recommendation:** Highlights the **Best Pick for Single-Color Print** banner at the top so you can evenly distribute wear across all four toolheads during single-extruder jobs.
- **Three Scoring Modes:** Switch between **Filament** (`1 pt / 100 m`), **Dock Swaps** (`1 pt / 100 swaps`), or **Hybrid** (`50% Filament + 50% Dock Swaps`) at any time without altering underlying counters.
- **Mainsail & Fluidd Integration:** Toggle the **Sidebar Link** and **Dashboard Card** directly from the top toolbar (`ON`/`OFF`), or via *Firmware Config* on **paxx12 Extended Firmware**.
- **Safe Reset & Backup/Restore:** Includes a hardware-ID-verified confirmation modal before resetting a toolhead (e.g., after a nozzle swap or maintenance) plus one-click JSON **Backup** & **Restore**.

## Understanding the Numbers & UI

### Wear Points & Relative Percentages (`0%–100%`)
The percentage on each toolhead card is a **peer-to-peer comparison across your four toolheads**, not a fixed hardware lifespan limit:
- **100% (`Highest Wear`):** Anchored by whichever toolhead currently has the highest wear points in the selected scoring mode.
- **0%–99%:** Each remaining toolhead's score divided by the highest toolhead's score (`toolhead_pts / max_pts`).
- **Balancing Wear:** Running single-color prints on the **`Lowest Wear`** toolhead brings its percentage up toward the others so nozzles, extruder gears, and dock mechanisms wear evenly.

### Scoring Modes
- **Filament (`1 pt / 100 m`):** Measures cumulative extruded filament length (`m`) and estimated weight (`g`) during active prints.
- **Dock Swaps (`1 pt / 100 swaps`):** Counts toolhead pick-and-place dock changes (`T0`–`T3` swaps) to track mechanical dock/coupler wear.
- **Hybrid (`50/50`):** Combines both metrics (`0.5 × Filament pts + 0.5 × Dock Swap pts`) for an overall wear view.

### Wear Tier Badges
- **`LOWEST WEAR` (Green):** The least-worn toolhead—recommended for your next single-color print.
- **`LOW WEAR` (Yellow):** Under 50% of the most-worn toolhead's points.
- **`MODERATE WEAR` (Orange):** Between 50% and 95% of the most-worn toolhead's points.
- **`HIGHEST WEAR` (Red):** At or within 5% of the highest wear score (`95%–100%`).

### Toolbar Controls
- **Sidebar Link (`ON` / `OFF`):** Adds or removes the **Toolhead Wear** shortcut in the Mainsail/Fluidd left navigation bar.
- **Dashboard Card (`ON` / `OFF`):** Shows or hides the compact Toolhead Wear summary card directly on the Mainsail/Fluidd main dashboard.
- **Backup / Restore:** Downloads or imports `/oem/printer_data/config/persistent/toolhead_wear.json` so you can migrate or safeguard your wear history.
- **Reset `T0`–`T3`:** Zeros out filament and swap counters for that specific physical toolhead ID after maintenance or nozzle replacement.

## Installation (via SSH)

```sh
mkdir -p /oem/printer_data/mods
cd /oem/printer_data/mods
git clone [https://github.com/mastamoon/snapmaker-u1-toolhead-wear.git](https://github.com/mastamoon/snapmaker-u1-toolhead-wear.git)
sh /oem/printer_data/mods/snapmaker-u1-toolhead-wear/install.sh
```

Then open `http://<printer-ip>/toolhead-wear/` in your browser (or use the **Toolhead Wear** link in the Mainsail/Fluidd sidebar).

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
