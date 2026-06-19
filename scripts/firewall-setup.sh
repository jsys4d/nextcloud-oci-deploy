#!/bin/bash
# ============================================================
# firewall-setup.sh — Hardening UFW para VM Oracle Cloud
# Ubuntu 22.04 — Nextcloud server
# ============================================================

echo "[*] Configurando UFW..."

# Reset a estado limpio
ufw --force reset

# Política por defecto: denegar entrada, permitir salida
ufw default deny incoming
ufw default allow outgoing

# SSH (imprescindible — no cerrar nunca)
ufw allow 22/tcp comment 'SSH'

# HTTP y HTTPS para Nextcloud + Certbot
ufw allow 80/tcp comment 'HTTP - Certbot + redirect'
ufw allow 443/tcp comment 'HTTPS - Nextcloud SSL'

# Activar UFW
ufw --force enable

echo "[*] Estado del firewall:"
ufw status verbose

echo ""
echo "[!] RECUERDA: En Oracle Cloud también debes abrir los puertos"
echo "    en Security Lists > Ingress Rules del VCN"
