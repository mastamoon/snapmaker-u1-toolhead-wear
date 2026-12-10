#!/bin/sh
set -e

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

chmod 755 /etc/init.d/S99toolhead-wear /usr/local/toolhead-wear/toolhead-wear-tracker.py
chmod 644 /etc/nginx/fluidd.d/toolhead-wear.conf \
          /usr/local/toolhead-wear/html/index.html \
          /usr/local/toolhead-wear/nginx-sidebar.conf \
          /usr/local/toolhead-wear/toolhead-wear-sidebar.js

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

nginx -t && /etc/init.d/S50nginx reload || true
/etc/init.d/S99toolhead-wear restart

echo "Done! Open http://<printer-ip>/toolhead-wear/ in your browser."
