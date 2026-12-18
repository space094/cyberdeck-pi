# Cyberdeck: red portátil para Raspberry Pi

Scripts que convierten una Raspberry Pi Zero 2W en un punto de acceso portátil. La Pi crea siempre su propia red Wi-Fi fija y usa otra red como salida a internet: el Wi-Fi del lugar, el hotspot del teléfono o un módem LTE por USB. Así se puede conectar al equipo en terreno sin depender de la red disponible.

## Cómo funciona

```
  Teléfono / tablet / PC
          │  Wi-Fi
          ▼
  ┌──────────────────────┐
  │ uap0  (AP fijo)      │  192.168.50.1 · DHCP .10 a .50
  │   │                  │
  │   │  NAT (iptables)  │
  │   ▼                  │
  │ wlan0 o usb0         │  salida a internet intercambiable
  └──────────────────────┘
          │
          ▼
  Wi-Fi del lugar · hotspot del teléfono · módem LTE (usb0)
```

- **`uap0`** es una interfaz virtual de punto de acceso creada sobre la misma radio que `wlan0`.
- **Una sola radio no puede usar dos canales a la vez**, así que al conectarse a una red de salida el script copia su canal al punto de acceso y reinicia `hostapd`.
- Al arrancar, `uap0-setup.service` crea la interfaz, espera la ruta a internet y activa el NAT automáticamente.

## Estructura

```
red/
  install.sh                   Instalación única (paquetes, configuración y servicio)
  setup-uap0.sh                Crea uap0, sincroniza el canal y activa el NAT al arrancar
  switch-uplink.sh             Cambia la salida a internet: <SSID> o usb0
  hostapd-uap0.conf            Configuración del punto de acceso
  dnsmasq-uap0.conf            DHCP y DNS para los clientes
  uap0-setup.service           Servicio systemd de arranque
  register-networks.ejemplo.sh Plantilla para registrar las redes de salida
panel/
  panel.sh                     Panel de estado y menú al abrir una sesión SSH
herramientas/
  diagnostico-recursos.sh      Consumo de RAM y CPU, servicios activos y tamaño de los logs
```

## Instalación

```bash
cd red
cp register-networks.ejemplo.sh register-networks.sh   # completar con las redes reales
sudo ./register-networks.sh
# cambiar wpa_passphrase en hostapd-uap0.conf antes de instalar
sudo ./install.sh
sudo reboot
```

Para cambiar la salida a internet manualmente:

```bash
sudo switch-uplink.sh NOMBRE_DE_LA_RED
sudo switch-uplink.sh usb0
```

## Panel de estado

`panel.sh` muestra temperatura, RAM, disco, clientes conectados al punto de acceso, la red de salida con su señal, la IP de Tailscale y el estado de `hostapd`, `dnsmasq`, Mosquitto y Node-RED. Incluye un menú para activar o desactivar Bluetooth, cambiar la red de salida y reiniciar Node-RED.

## Problemas resueltos en el camino

- `hostapd` no arrancaba porque su unidad systemd busca literalmente `/etc/hostapd/hostapd.conf`: se resolvió con un enlace simbólico.
- Los clientes no se conectaban porque el punto de acceso usaba un canal fijo distinto al de `wlan0`: ahora el canal se lee y se copia en cada cambio.
- `nmcli device wifi connect` fallaba con perfiles ya guardados: se usa `nmcli connection up`.

## Cómo se desarrolló

Desarrollado con asistencia de IA. El diseño de la red, las pruebas en el equipo y las decisiones son mías.
