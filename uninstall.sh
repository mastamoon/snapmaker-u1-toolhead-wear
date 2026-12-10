#!/bin/sh
set -e

echo "Uninstalling Snapmaker U1 Toolhead Wear Tracker..."

if [ -x /etc/init.d/S99toolhead-wear ]; then
    /etc/init.d/S99toolhead-wear stop || true
fi

python3 -c '
tag="<script defer src=\"/toolhead-wear-sidebar.js\"></script>"
for p in ("/home/lava/mainsail/index.html", "/home/lava/fluidd/index.html"):
    try:
        s=open(p,"r",encoding="utf-8",errors="ignore").read()
        if tag in s:
            open(p,"w",encoding="utf-8").write(s.replace(tag+"\n","").replace(tag,""))
    except FileNotFoundError:
        pass
'

rm -f /etc/init.d/S99toolhead-wear \
      /etc/nginx/fluidd.d/toolhead-wear.conf \
      /etc/nginx/fluidd.d/toolhead-wear-sidebar.conf \
      /usr/local/toolhead-wear/toolhead-wear-tracker.py \
      /usr/local/share/firmware-config/functions/12_links_toolhead_wear.yaml \
      /usr/local/share/firmware-config/functions/22_settings_toolhead_wear.yaml \
      /oem/printer_data/config/extended/toolhead_wear_balance.enabled \
      /oem/printer_data/config/extended/toolhead_wear_sidebar.enabled \
      /oem/printer_data/config/extended/toolhead_wear_card.enabled

rm -rf /usr/local/toolhead-wear

if [ -x /etc/init.d/S99firmware-config ]; then
    /etc/init.d/S99firmware-config restart || true
fi

nginx -t && /etc/init.d/S50nginx reload || true

echo "Uninstalled (kept /oem/printer_data/config/persistent/toolhead_wear.json)."
