#!/bin/bash
# Panel de estado y control - CyberDeck
# Se muestra al abrir una sesión SSH interactiva

C_RESET="\e[0m"
C_TITLE="\e[1;36m"
C_LABEL="\e[1;37m"
C_OK="\e[1;32m"
C_ERR="\e[1;31m"

svc_status() {
    if systemctl is-active --quiet "$1"; then
        echo -e "${C_OK}activo${C_RESET}"
    else
        echo -e "${C_ERR}detenido${C_RESET}"
    fi
}

svc_status_simple() {
    systemctl is-active --quiet "$1" && echo "activo" || echo "inactivo"
}

mostrar_estado() {
    HOSTNAME=$(hostname)
    UPTIME=$(uptime -p)
    CPU_TEMP=$(vcgencmd measure_temp 2>/dev/null | cut -d= -f2)
    RAM=$(free -h | awk '/Mem:/ {print $3" / "$2}')
    DISK=$(df -h / | awk 'NR==2 {print $3" / "$2" ("$5")"}')

    UAP0_IP=$(ip -4 addr show uap0 2>/dev/null | awk '/inet /{print $2}')
    WLAN0_SSID=$(iwgetid -r 2>/dev/null)
    WLAN0_SIGNAL=$(iw dev wlan0 link 2>/dev/null | awk '/signal/{print $2" "$3}')
    TAILSCALE_IP=$(tailscale ip -4 2>/dev/null)
    CLIENTES=$(iw dev uap0 station dump 2>/dev/null | grep -c "^Station")

    BATERIA="No detectada"
    if [ -f /sys/class/power_supply/battery/capacity ]; then
        BATERIA=$(cat /sys/class/power_supply/battery/capacity)"%"
    fi

    echo -e "${C_TITLE}┌──────────────────────────────────────────┐${C_RESET}"
    printf "${C_TITLE}│  CYBERDECK · %-29s│${C_RESET}\n" "$HOSTNAME"
    echo -e "${C_TITLE}├──────────────────────────────────────────┤${C_RESET}"
    echo -e "${C_LABEL} Uptime:${C_RESET}     $UPTIME"
    echo -e "${C_LABEL} CPU temp:${C_RESET}   ${CPU_TEMP:-N/D}"
    echo -e "${C_LABEL} RAM:${C_RESET}        $RAM"
    echo -e "${C_LABEL} Disco:${C_RESET}      $DISK"
    echo -e "${C_LABEL} Batería:${C_RESET}    $BATERIA"
    echo -e "${C_TITLE}├──────────────────────────────────────────┤${C_RESET}"
    echo -e "${C_LABEL} uap0 (AP fijo):${C_RESET}  ${UAP0_IP:-sin IP}"
    echo -e "${C_LABEL} Clientes AP:${C_RESET}     ${CLIENTES:-0}"
    echo -e "${C_LABEL} wlan0 (uplink):${C_RESET}  ${WLAN0_SSID:-sin conexión} ${WLAN0_SIGNAL}"
    echo -e "${C_LABEL} Tailscale:${C_RESET}       ${TAILSCALE_IP:-desconectado}"
    echo -e "${C_LABEL} Bluetooth:${C_RESET}       $(svc_status_simple bluetooth)"
    echo -e "${C_TITLE}├──────────────────────────────────────────┤${C_RESET}"
    echo -e " hostapd:   $(svc_status hostapd)   dnsmasq:  $(svc_status dnsmasq)"
    echo -e " mosquitto: $(svc_status mosquitto) node-red: $(svc_status nodered)"
    echo -e "${C_TITLE}└──────────────────────────────────────────┘${C_RESET}"
}

toggle_bluetooth() {
    if systemctl is-active --quiet bluetooth; then
        sudo systemctl disable --now bluetooth hciuart
        echo "Bluetooth desactivado"
    else
        sudo systemctl enable --now bluetooth hciuart
        echo "Bluetooth activado"
    fi
}

cambiar_red() {
    echo "Redes guardadas:"
    nmcli -t -f NAME,TYPE connection show | awk -F: '$2=="802-11-wireless"{print " - "$1}'
    read -rp "Nombre de la red (o 'usb0' para LilyGO): " red
    sudo switch-uplink.sh "$red"
}

mostrar_estado

while true; do
    echo
    echo "──────────── MENÚ ────────────"
    echo " 1) Actualizar estado"
    echo " 2) Bluetooth ($(svc_status_simple bluetooth))"
    echo " 3) Cambiar red de salida"
    echo " 4) Reiniciar Node-RED"
    echo " 5) Salir a la terminal"
    read -rp "Elige una opción: " opcion
    case "$opcion" in
        1) mostrar_estado ;;
        2) toggle_bluetooth ;;
        3) cambiar_red ;;
        4) sudo systemctl restart nodered && echo "Node-RED reiniciado" ;;
        5) break ;;
        *) echo "Opción inválida" ;;
    esac
done
