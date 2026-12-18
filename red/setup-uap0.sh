#!/bin/bash
set -e

PHY_IFACE="wlan0"
AP_IFACE="uap0"
AP_IP="192.168.50.1/24"
AP_SUBNET="192.168.50.0/24"

rfkill unblock wifi

if ! iw dev | grep -q "$AP_IFACE"; then
    iw dev "$PHY_IFACE" interface add "$AP_IFACE" type __ap
fi

ip link set "$AP_IFACE" up
ip addr flush dev "$AP_IFACE"
ip addr add "$AP_IP" dev "$AP_IFACE"

ln -sf /etc/hostapd/hostapd-uap0.conf /etc/hostapd/hostapd.conf

# Espera a que wlan0 tenga canal y a que exista una ruta a internet activa
CHANNEL=""
UPLINK_IFACE=""
for i in $(seq 1 20); do
    CHANNEL=$(iw dev "$PHY_IFACE" info | awk '/channel/ {print $2}')
    UPLINK_IFACE=$(ip route | awk '/^default/ {print $5; exit}')
    if [ -n "$CHANNEL" ] && [ -n "$UPLINK_IFACE" ]; then
        break
    fi
    sleep 1
done

if [ -n "$CHANNEL" ]; then
    sed -i "s/^channel=.*/channel=$CHANNEL/" /etc/hostapd/hostapd-uap0.conf
fi

systemctl restart hostapd
systemctl restart dnsmasq

echo 1 > /proc/sys/net/ipv4/ip_forward

if [ -n "$UPLINK_IFACE" ]; then
    iptables -t nat -F POSTROUTING
    iptables -F FORWARD
    iptables -t nat -A POSTROUTING -s "$AP_SUBNET" -o "$UPLINK_IFACE" -j MASQUERADE
    iptables -A FORWARD -i "$AP_IFACE" -o "$UPLINK_IFACE" -j ACCEPT
    iptables -A FORWARD -i "$UPLINK_IFACE" -o "$AP_IFACE" -m state --state RELATED,ESTABLISHED -j ACCEPT
fi
