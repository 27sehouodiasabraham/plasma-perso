#!/bin/sh
# Liste les réseaux Wi-Fi visibles. Usage : wifi-list.sh [yes|no]  (yes = relancer un scan)
export LC_ALL=C
if [ "$1" = "yes" ]; then
    nmcli dev wifi rescan >/dev/null 2>&1
    sleep 2
fi
nmcli -t -f IN-USE,SSID,BSSID,SIGNAL,SECURITY,RATE dev wifi list --rescan no 2>/dev/null | sed 's/^/AP:/'
nmcli -t -f NAME,TYPE con show 2>/dev/null | grep ':802-11-wireless$' | sed 's/:802-11-wireless$//' | sed 's/^/SAVED:/'
