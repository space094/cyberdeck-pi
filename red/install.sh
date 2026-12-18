#!/bin/bash
# Instalacion unica del AP fijo (uap0) + salida a internet automatica
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "1/6 Instalando paquetes necesarios..."
apt-get install -y hostapd dnsmasq iw

echo "2/6 Copiando configuracion de hostapd..."
cp "$SCRIPT_DIR/hostapd-uap0.conf" /etc/hostapd/hostapd-uap0.conf
sed -i 's|^#\?DAEMON_CONF=.*|DAEMON_CONF="/etc/hostapd/hostapd-uap0.conf"|' /etc/default/hostapd

echo "3/6 Copiando configuracion de dnsmasq..."
cp "$SCRIPT_DIR/dnsmasq-uap0.conf" /etc/dnsmasq.d/uap0.conf

echo "4/6 Instalando scripts de red..."
cp "$SCRIPT_DIR/setup-uap0.sh" /usr/local/bin/setup-uap0.sh
cp "$SCRIPT_DIR/switch-uplink.sh" /usr/local/bin/switch-uplink.sh
chmod +x /usr/local/bin/setup-uap0.sh /usr/local/bin/switch-uplink.sh

echo "5/6 Instalando servicio systemd..."
cp "$SCRIPT_DIR/uap0-setup.service" /etc/systemd/system/uap0-setup.service
systemctl daemon-reload
systemctl disable hostapd dnsmasq 2>/dev/null || true
systemctl enable uap0-setup

echo "6/6 Listo. Reinicia la Pi para activar todo: sudo reboot"
echo "Tras reiniciar, el AP y la salida a internet quedan automaticos."
echo "Para forzar manualmente otra red: sudo switch-uplink.sh <SSID_o_usb0>"
