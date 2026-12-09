#!/bin/sh
set -e

echo "Uninstalling Snapmaker U1 Toolhead Wear Tracker..."

if [ -x /etc/init.d/S99toolhead-wear ]; then
    /etc/init.d/S99toolhead-wear stop || true
fi

rm -f /etc/init.d/S99toolhead-wear \
      /etc/nginx/fluidd.d/toolhead-wear.conf \
      /etc/nginx/fluidd.d/toolhead-wear-sidebar.conf \
      /usr/local/sbin/toolhead-wear-tracker.py \
      /usr/local/share/firmware-config/functions/12_links_toolhead_wear.yaml \
      /usr/local/share/firmware-config/functions/22_settings_toolhead_wear.yaml \
      /oem/printer_data/config/extended/toolhead_wear_balance.enabled \
      /oem/printer_data/config/extended/toolhead_wear_sidebar.enabled
rm -rf /usr/local/toolhead-wear

if [ -f /home/lava/mainsail/index.html ]; then
    python3 -c '
p="/home/lava/mainsail/index.html"
tag="<script defer src=\"/toolhead-wear-sidebar.js\"></script>"
s=open(p,"r",encoding="utf-8",errors="ignore").read()
s=s.replace(tag+"\n","").replace(tag,"")
open(p,"w",encoding="utf-8").write(s)
'
fi

nginx -t && /etc/init.d/S50nginx reload || true

echo "Uninstalled. Historical data was preserved at /oem/printer_data/config/persistent/toolhead_wear.json"
