#!/bin/sh
set -e
if command -v curl >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:7125/printer/objects/query?print_stats" 2>/dev/null | grep -q '"state": *"printing"'; then
    echo "Error: A print is currently in progress. Please wait until it finishes." >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_SRC="$SCRIPT_DIR/root"

echo "Installing Snapmaker U1 Toolhead Wear Tracker..."

mkdir -p /etc/init.d \
         /etc/nginx/fluidd.d \
         /usr/local/toolhead-wear \
         /usr/local/toolhead-wear/html \
         /oem/printer_data/config/extended \
         /oem/printer_data/config/persistent

cp "$ROOT_SRC/etc/init.d/S99toolhead-wear" /etc/init.d/S99toolhead-wear
cp "$ROOT_SRC/etc/nginx/fluidd.d/toolhead-wear.conf" /etc/nginx/fluidd.d/toolhead-wear.conf
cp "$ROOT_SRC/usr/local/toolhead-wear/toolhead-wear-tracker.py" /usr/local/toolhead-wear/toolhead-wear-tracker.py
cp "$ROOT_SRC/usr/local/toolhead-wear/html/index.html" /usr/local/toolhead-wear/html/index.html
cp "$ROOT_SRC/usr/local/toolhead-wear/nginx-sidebar.conf" /usr/local/toolhead-wear/nginx-sidebar.conf
cp "$ROOT_SRC/usr/local/toolhead-wear/toolhead-wear-sidebar.js" /usr/local/toolhead-wear/toolhead-wear-sidebar.js

if [ ! -f /usr/local/toolhead-wear/release_info.json ]; then
    VERSION=""
    if [ -f "$SCRIPT_DIR/release_info.json" ]; then
        cp "$SCRIPT_DIR/release_info.json" /usr/local/toolhead-wear/release_info.json
    else
        if command -v curl >/dev/null 2>&1; then
            VERSION="$(curl -fsSL "https://api.github.com/repos/mastamoon/snapmaker-u1-toolhead-wear/releases/latest" 2>/dev/null | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
        fi
        [ -n "$VERSION" ] || VERSION="v1.0.0"
        cat << RINFO > /usr/local/toolhead-wear/release_info.json
{
  "project_name": "snapmaker-u1-toolhead-wear",
  "project_owner": "mastamoon",
  "version": "$VERSION"
}
RINFO
    fi
fi

chmod 755 /usr/local/toolhead-wear /usr/local/toolhead-wear/html \
          /etc/init.d/S99toolhead-wear /usr/local/toolhead-wear/toolhead-wear-tracker.py
chmod 644 /etc/nginx/fluidd.d/toolhead-wear.conf \
          /usr/local/toolhead-wear/html/index.html \
          /usr/local/toolhead-wear/nginx-sidebar.conf \
          /usr/local/toolhead-wear/toolhead-wear-sidebar.js \
          /usr/local/toolhead-wear/release_info.json

if id lava >/dev/null 2>&1; then
    chown -R lava:lava /usr/local/toolhead-wear
fi

if [ -d /usr/local/share/firmware-config/functions ]; then
    echo "Detected Extended Firmware Config UI; installing settings cards..."
    cp "$ROOT_SRC/usr/local/share/firmware-config/functions/12_links_toolhead_wear.yaml" /usr/local/share/firmware-config/functions/
    cp "$ROOT_SRC/usr/local/share/firmware-config/functions/22_settings_toolhead_wear.yaml" /usr/local/share/firmware-config/functions/
    chmod 644 /usr/local/share/firmware-config/functions/12_links_toolhead_wear.yaml \
              /usr/local/share/firmware-config/functions/22_settings_toolhead_wear.yaml
    if [ ! -f /oem/printer_data/config/persistent/toolhead_wear.json ] && [ ! -f /oem/printer_data/config/extended/toolhead_wear_balance.enabled ]; then
        touch /oem/printer_data/config/extended/toolhead_wear_balance.enabled
        chmod 644 /oem/printer_data/config/extended/toolhead_wear_balance.enabled
    fi
    if [ -x /etc/init.d/S99firmware-config ]; then
        /etc/init.d/S99firmware-config restart || true
    fi
else
    echo "Stock firmware environment detected; enabling service and Mainsail/Fluidd dashboard card..."
    touch /oem/printer_data/config/extended/toolhead_wear_balance.enabled
    touch /oem/printer_data/config/extended/toolhead_wear_sidebar.enabled
    touch /oem/printer_data/config/extended/toolhead_wear_card.enabled
    chmod 644 /oem/printer_data/config/extended/toolhead_wear_balance.enabled \
              /oem/printer_data/config/extended/toolhead_wear_sidebar.enabled \
              /oem/printer_data/config/extended/toolhead_wear_card.enabled
    cp /usr/local/toolhead-wear/nginx-sidebar.conf /etc/nginx/fluidd.d/toolhead-wear-sidebar.conf
    chmod 644 /etc/nginx/fluidd.d/toolhead-wear-sidebar.conf
fi

if [ -f /oem/printer_data/config/extended/toolhead_wear_sidebar.enabled ] || [ -f /oem/printer_data/config/extended/toolhead_wear_card.enabled ]; then
    python3 -c '
tag="<script defer src=\"/toolhead-wear-sidebar.js\"></script>"
for p in ("/home/lava/mainsail/index.html", "/home/lava/fluidd/index.html"):
    try:
        s=open(p,"r",encoding="utf-8",errors="ignore").read()
        s=s.replace(tag+"\n","").replace(tag,"")
        if "</body>" in s:
            open(p,"w",encoding="utf-8").write(s.replace("</body>",tag+"\n</body>",1))
    except FileNotFoundError:
        pass
'
fi

if [ -f /oem/printer_data/config/moonraker.conf ] && grep -q 'extended/moonraker/\*\.cfg' /oem/printer_data/config/moonraker.conf; then
    mkdir -p /oem/printer_data/config/extended/moonraker
    if ! grep -rq '^\[update_manager toolhead_wear\]' /oem/printer_data/config/extended/moonraker/ 2>/dev/null; then
        cat << 'MRMOD' > /oem/printer_data/config/extended/moonraker/toolhead_wear.cfg
[update_manager toolhead_wear]
type: zip
channel: stable
repo: mastamoon/snapmaker-u1-toolhead-wear
path: /usr/local/toolhead-wear
is_system_service: False
MRMOD
        chmod 644 /oem/printer_data/config/extended/moonraker/toolhead_wear.cfg
        for s in /etc/init.d/*moonraker*; do [ -x "$s" ] && "$s" restart || true; done
    fi
elif [ -f /oem/printer_data/config/moonraker.conf ]; then
    grep -q '^\[update_manager\]' /oem/printer_data/config/moonraker.conf || cat << 'MRBASE' >> /oem/printer_data/config/moonraker.conf

[update_manager]
enable_system_updates: False
MRBASE
    grep -q '^\[update_manager toolhead_wear\]' /oem/printer_data/config/moonraker.conf || cat << 'MRMOD' >> /oem/printer_data/config/moonraker.conf

[update_manager toolhead_wear]
type: zip
channel: stable
repo: mastamoon/snapmaker-u1-toolhead-wear
path: /usr/local/toolhead-wear
is_system_service: False
MRMOD
    for s in /etc/init.d/*moonraker*; do [ -x "$s" ] && "$s" restart || true; done
fi

nginx -t && /etc/init.d/S50nginx reload || true
/etc/init.d/S99toolhead-wear restart

echo "Done! Open http://<printer-ip>/toolhead-wear/ in your browser."
