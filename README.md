# Toolhead Usage Monitor for Snapmaker U1

Track per-toolhead usage across all four Snapmaker U1 extruders (`T0`–`T3`) so you can balance single-color prints, monitor nozzle and extruder activity, and keep usage even across your machine.

## What It Does

- **Tracks usage per physical toolhead (`T0`–`T3`)** using each toolhead's hardware **Serial ID**, so usage stats follow the toolhead accurately.
- **Recommends the best toolhead** for your next single-color print based on the lowest share of machine total.
- **Integrates directly into Mainsail & Fluidd** with a native dashboard card, a left-hand sidebar link, and a full-page management view.
- **Updates automatically via Moonraker Update Manager** once enabled in Firmware Config.

---

## Enabling in Firmware Config

Enable or disable the service, web UI, and Moonraker Update Manager entry from **Firmware Config → TOOLHEAD_USAGE**:

![Firmware Config Toggle](docs/images/firmware-config-toggle.png)

- **Enabled**: Starts the background tracker service, injects the Mainsail/Fluidd dashboard card and sidebar link, and registers `toolhead_wear` in Moonraker's Update Manager.
- **Disabled**: Stops the service and cleanly removes the UI hooks and Update Manager entry.

---

## Mainsail & Fluidd Integration

Once enabled, **Toolhead Usage Monitor** appears both as a **TOOLHEAD USAGE** link in the left sidebar and as a live card right on your dashboard:

![Mainsail Dashboard Integration](docs/images/mainsail-dashboard.png)

### Dashboard Card Breakdown

![Toolhead Usage Monitor Dashboard Card](docs/images/dashboard-card.png)

- **View Modes (`Filament` / `Swaps` / `Hybrid`)**: Switch between filament extruded (meters & grams), toolhead swap count, or a combined hybrid usage score.
- **Best Pick Banner**: Highlights the least-used toolhead (including its currently loaded material or `Empty` status), its share of total usage, and the machine-wide total.
- **Per-Toolhead Rows (`T0`–`T3`)**: Shows each toolhead's loaded material, a color-coded usage badge (`LOWEST`, `LOW`, `MODERATE`, `HIGHEST`), a visual usage bar, exact filament extruded (`m` and `g`), and percentage of total machine usage.
- **Full View (`↗`)**: Opens the dedicated full-page interface at `/toolhead-wear/`.

---

## Full View (`/toolhead-wear/`)

![Toolhead Usage Monitor Full View](docs/images/full-view.png)

The full-page view includes everything from the dashboard card plus management and layout controls:

- **Top Toolbar**
  - **Mode Switcher (`Filament`, `Toolhead Swaps`, `Hybrid`)**: Compare usage by extruded filament, tool changes, or a weighted hybrid view.
  - **`⬇ Backup` / `⬆ Restore`**: Export your usage history to a local backup file or restore it after a reset or firmware change.
  - **`Sidebar: ON/OFF` & `Dashboard Card: ON/OFF`**: Toggle the Mainsail/Fluidd sidebar entry and dashboard card independently without disabling background tracking.
  - **`↻ Refresh`**: Immediately pulls the latest toolhead metrics from the tracker service.
- **Detailed Toolhead Cards (`T0`–`T3`)**
  - Displays loaded material, usage tier badge, percentage of total machine usage, total filament (`m` and `g`), and the toolhead's unique hardware **Serial ID**.
  - **`Reset T0` – `Reset T3`**: Resets an individual toolhead's counter (for example, after replacing a nozzle or hotend).

---

## Updates

This mod is managed through **Moonraker Update Manager** (`toolhead_wear`). When a new release is published, you can update directly from **Machine → Update Manager** in Mainsail or Fluidd.
