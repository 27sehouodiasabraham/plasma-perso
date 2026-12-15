#!/bin/sh
# Collecte l'état du système en lignes clé=valeur (lu par Backend.qml).
export LC_ALL=C

# --- Batterie ---
bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n 1)
if [ -n "$bat" ]; then
    echo "bat_cap=$(cat "$bat/capacity" 2>/dev/null)"
    echo "bat_status=$(cat "$bat/status" 2>/dev/null)"
fi

# --- Volume (PipeWire/WirePlumber, sinon PulseAudio) ---
if command -v wpctl >/dev/null 2>&1; then
    out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
    if [ -n "$out" ]; then
        echo "vol=$(echo "$out" | awk '{printf "%d", $2*100+0.5}')"
        case "$out" in *MUTED*) echo "muted=1" ;; *) echo "muted=0" ;; esac
    fi
elif command -v pactl >/dev/null 2>&1; then
    v=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -o '[0-9]*%' | head -n 1 | tr -d '%')
    m=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}')
    [ -n "$v" ] && echo "vol=$v"
    [ "$m" = "yes" ] && echo "muted=1" || echo "muted=0"
fi

# --- Luminosité de l'écran ---
d=$(ls -d /sys/class/backlight/* 2>/dev/null | head -n 1)
if [ -n "$d" ]; then
    echo "bl_dev=$(basename "$d")"
    echo "bl_cur=$(cat "$d/brightness" 2>/dev/null)"
    echo "bl_max=$(cat "$d/max_brightness" 2>/dev/null)"
fi

# --- Réseau ---
if command -v nmcli >/dev/null 2>&1; then
    echo "wifi_radio=$(nmcli radio wifi 2>/dev/null)"
    nmcli -t -f ACTIVE,SSID,SIGNAL dev wifi list --rescan no 2>/dev/null | grep '^yes:' | head -n 1 | sed 's/^/wifi_active=/'
    echo "eth=$(nmcli -t -f TYPE,STATE dev 2>/dev/null | grep -c '^ethernet:connected')"
fi

# --- Bluetooth ---
if command -v bluetoothctl >/dev/null 2>&1; then
    s=$(bluetoothctl show 2>/dev/null)
    case "$s" in
        *Controller*)
            echo "bt_present=1"
            case "$s" in *"Powered: yes"*) echo "bt_powered=1" ;; *) echo "bt_powered=0" ;; esac
            echo "bt_connected=$(bluetoothctl devices Connected 2>/dev/null | grep -c '^Device')"
            ;;
        *) echo "bt_present=0" ;;
    esac
fi

# --- Profils d'énergie ---
if command -v powerprofilesctl >/dev/null 2>&1; then
    echo "pp=$(powerprofilesctl get 2>/dev/null)"
    echo "pp_list=$(powerprofilesctl list 2>/dev/null | sed -n 's/^[* ] *\([a-z-]*\):.*/\1/p' | tr '\n' ',')"
fi

# --- Mode nuit (KWin Night Light) et schéma de couleurs ---
echo "night=$(kreadconfig6 --file kwinrc --group NightColor --key Active 2>/dev/null)"
echo "scheme=$(kreadconfig6 --file kdeglobals --group General --key ColorScheme 2>/dev/null)"
