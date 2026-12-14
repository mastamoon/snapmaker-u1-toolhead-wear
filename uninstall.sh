#!/bin/sh
set -e

if command -v curl >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:7125/printer/objects/query?print_stats" 2>/dev/null | grep -q '"state": *"printing"'; then
    echo "Error: A print is currently in progress. Please wait until it finishes." >&2
    exit 1
fi

echo "Uninstalling Snapmaker U1 Toolhead Wear Tracker..."

if [ -x /etc/init.d/S99toolhead-wear ]; then
    /etc/init.d/S99toolhead-wear stop || true
fi

python3 -c '
import re
tag="<script defer src=\"/toolhead-wear-sidebar.js\"></script>"
for p in ("/home/lava/mainsail/index.html", "/home/lava/fluidd/index.html"):
    try:
        s=open(p,"r",encoding="utf-8",errors="ignore").read()
        if tag in s:
            open(p,"w",encoding="utf-8").write(s.replace(tag+"\n","").replace(tag,""))
    except FileNotFoundError:
        pass
try:
    mp="/oem/printer_data/config/moonraker.conf"
    ms=open(mp,"r",encoding="utf-8").read()
    ms2=re.sub(r"\n*\[update_manager toolhead_wear\][\s\S]*?(?=\n\[|\Z)","",ms).rstrip()+"\n"
    if ms2 != ms:
        open(mp,"w",encoding="utf-8").write(ms2)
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

rm -rf /usr/local/toolhead-wear /home/lava/.local/share/toolhead-wear
rm -f /oem/printer_data/config/extended/moonraker/toolhead_wear.cfg

if [ -x /etc/init.d/S99firmware-config ]; then
    /etc/init.d/S99firmware-config restart || true
fi

for s in /etc/init.d/*moonraker*; do [ -x "$s" ] && "$s" restart || true; done

nginx -t && /etc/init.d/S50nginx reload || true

echo "Uninstalled (kept /oem/printer_data/config/persistent/toolhead_wear.json)."

