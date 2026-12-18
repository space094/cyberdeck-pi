#!/bin/bash
# Registra los perfiles de red conocidos para wlan0.
# Copia este archivo como register-networks.sh y reemplaza los valores de ejemplo
# (no subas el archivo con tus redes y contraseñas reales al repositorio).
set -e

nmcli connection add type wifi ifname wlan0 con-name "RED_CASA" ssid "RED_CASA" -- wifi-sec.key-mgmt wpa-psk wifi-sec.psk "CLAVE_RED_CASA"
nmcli connection add type wifi ifname wlan0 con-name "HOTSPOT_TELEFONO" ssid "HOTSPOT_TELEFONO" -- wifi-sec.key-mgmt wpa-psk wifi-sec.psk "CLAVE_HOTSPOT"

echo "Perfiles registrados: RED_CASA, HOTSPOT_TELEFONO"
