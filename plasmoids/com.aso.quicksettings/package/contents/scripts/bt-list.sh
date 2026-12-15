#!/bin/sh
# Liste les appareils Bluetooth connus avec leurs infos (nom, connecté, RSSI, batterie...).
# Usage : bt-list.sh [scan]   (scan = recherche de 8 s avant de lister)
export LC_ALL=C
if [ "$1" = "scan" ]; then
    bluetoothctl --timeout 8 scan on >/dev/null 2>&1
fi
for mac in $(bluetoothctl devices 2>/dev/null | awk '$1=="Device"{print $2}'); do
    echo "DEVICE $mac"
    bluetoothctl info "$mac" 2>/dev/null
done
