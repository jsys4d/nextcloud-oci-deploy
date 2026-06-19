#!/bin/bash
# ============================================================
# duckdns-renew.sh — Actualiza IP dinámica en DuckDNS
# Ejecutar via cron cada 5 minutos:
#   */5 * * * * /opt/scripts/duckdns-renew.sh >> /var/log/duckdns.log 2>&1
# ============================================================

DOMAIN="tu_subdominio"
TOKEN="tu_token_duckdns"
LOG="/var/log/duckdns.log"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Actualizando DuckDNS..."
RESPONSE=$(curl -s "https://www.duckdns.org/update?domains=${DOMAIN}&token=${TOKEN}&ip=")

if [ "$RESPONSE" = "OK" ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] OK — IP actualizada correctamente"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR — Respuesta: $RESPONSE"
fi
