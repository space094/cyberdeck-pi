#!/bin/bash
echo "== Top 5 por RAM =="
ps aux --sort=-%mem | head -6

echo -e "\n== Top 5 por CPU =="
ps aux --sort=-%cpu | head -6

echo -e "\n== Memoria total =="
free -h

echo -e "\n== Swap =="
swapon --show

echo -e "\n== gpu_mem actual =="
grep -i gpu_mem /boot/firmware/config.txt 2>/dev/null || grep -i gpu_mem /boot/config.txt 2>/dev/null || echo "No definido (usando default)"

echo -e "\n== Servicios habilitados al arranque =="
systemctl list-unit-files --state=enabled --type=service --no-pager

echo -e "\n== Tamaño de logs systemd =="
journalctl --disk-usage
