#!/bin/bash
# ============================================================
# nextcloud-hardening.sh — Post-deploy hardening via occ
# Ejecutar dentro del contenedor o con docker exec
# ============================================================

NC_CONTAINER="nextcloud-app"
DOMAIN="tudominio.duckdns.org"
SERVER_IP="0.0.0.0"  # Sustituir por IP real de la VM

echo "[*] Aplicando configuración de seguridad en Nextcloud..."

# Añadir dominios de confianza
docker exec -u www-data $NC_CONTAINER php occ config:system:set trusted_domains 0 --value="localhost"
docker exec -u www-data $NC_CONTAINER php occ config:system:set trusted_domains 1 --value="$DOMAIN"
docker exec -u www-data $NC_CONTAINER php occ config:system:set trusted_domains 2 --value="$SERVER_IP"

# Forzar HTTPS
docker exec -u www-data $NC_CONTAINER php occ config:system:set overwriteprotocol --value="https"
docker exec -u www-data $NC_CONTAINER php occ config:system:set forcessl --value=true --type=boolean

# Desactivar enumeración de usuarios (privacidad)
docker exec -u www-data $NC_CONTAINER php occ config:app:set core shareapi_allow_share_dialog_user_enumeration --value="no"

# Desactivar federación externa
docker exec -u www-data $NC_CONTAINER php occ config:app:set federation enabled --value="no"

# Retención papelera 60 días
docker exec -u www-data $NC_CONTAINER php occ config:system:set trashbin_retention_obligation --value="auto, 60"

# Cuotas por defecto (1GB por usuario)
docker exec -u www-data $NC_CONTAINER php occ config:app:set files default_quota --value="1 GB"

# Desactivar compartición pública por defecto
docker exec -u www-data $NC_CONTAINER php occ config:app:set core shareapi_allow_public_upload --value="no"

echo "[*] Hardening completado. Verifica en Admin > Seguridad."
