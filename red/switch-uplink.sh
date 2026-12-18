#!/bin/bash
# Uso: switch-uplink.sh <ssid_wifi> | usb0
set -e

TARGET="$1"
AP_IFACE="uap0"
AP_SUBNET="192.168.50.0/24"

if [ -z "$TARGET" ]; then
    echo "Uso: $0 <nombre_red_wifi | usb0>"
    exit 1
fi

if [ "$TARGET" == "usb0" ]; then
    UPLINK_IFACE="usb0"
else
    nmcli connection up "$TARGET"
    UPLINK_IFACE="wlan0"

    sleep 2
    CHANNEL=$(iw dev wlan0 info | awk '/channel/ {print $2}')
    if [ -n "$CHANNEL" ]; then
        sed -i "s/^channel=.*/channel=$CHANNEL/" /etc/hostapd/hostapd-uap0.conf
        systemctl restart hostapd
    fi
fi

iptables -t nat -F POSTROUTING
iptables -F FORWARD
iptables -t nat -A POSTROUTING -s "$AP_SUBNET" -o "$UPLINK_IFACE" -j MASQUERADE
iptables -A FORWARD -i "$AP_IFACE" -o "$UPLINK_IFACE" -j ACCEPT
iptables -A FORWARD -i "$UPLINK_IFACE" -o "$AP_IFACE" -m state --state RELATED,ESTABLISHED -j ACCEPT

echo "Salida a internet activa via: $UPLINK_IFACE ($TARGET)"
