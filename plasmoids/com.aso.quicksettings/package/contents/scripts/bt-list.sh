#!/bin/sh
# Liste les appareils Bluetooth connus avec leurs infos (nom, connecté, RSSI, batterie...).
# Usage : bt-list.sh [scan [secondes]]   (scan = recherche avant de lister, 8 s par défaut)
export LC_ALL=C
if [ "$1" = "scan" ]; then
    bluetoothctl --timeout "${2:-8}" scan on >/dev/null 2>&1
fi
for mac in $(bluetoothctl devices 2>/dev/null | awk '$1=="Device"{print $2}'); do
    echo "DEVICE $mac"
    bluetoothctl info "$mac" 2>/dev/null
done
