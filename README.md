# ☁️ Nextcloud Self-Hosted — Oracle Cloud Free Tier

Despliegue completo de Nextcloud en producción sobre Oracle Cloud Infrastructure (OCI) Free Tier, con Docker Compose, Nginx como reverse proxy, SSL automático con Let's Encrypt y dominio dinámico DuckDNS.

> **Estado:** ✅ En producción en `nexycloud.duckdns.org`

---

## 🏗️ Stack Tecnológico

| Componente | Tecnología |
|---|---|
| Cloud Provider | Oracle Cloud Infrastructure (Frankfurt) |
| SO | Ubuntu 22.04 LTS |
| Contenedores | Docker + Docker Compose |
| Aplicación | Nextcloud 28 |
| Base de datos | MariaDB 10.11 |
| Reverse proxy | Nginx |
| SSL | Let's Encrypt (Certbot) |
| DNS dinámico | DuckDNS |
| Firewall | UFW + Oracle Security Lists |

---

## 🗂️ Estructura del repositorio

```
nextcloud-oci-deploy/
├── docker/
│   ├── docker-compose.yml      # Stack Nextcloud + MariaDB
│   └── .env.example            # Plantilla de variables de entorno
├── nginx/
│   └── nextcloud.conf          # Reverse proxy con SSL
├── scripts/
│   ├── firewall-setup.sh       # Hardening UFW
│   ├── duckdns-renew.sh        # Actualización IP dinámica (cron)
│   └── nextcloud-hardening.sh  # Post-deploy config via occ
└── docs/
    └── arquitectura.md         # Diagrama y decisiones de diseño
```

---

## 🚀 Despliegue paso a paso

### 1. Requisitos previos

- VM Oracle Cloud Free Tier (VM.Standard.E2.1.Micro, Ubuntu 22.04)
- Puerto 80 y 443 abiertos en Security Lists del VCN
- Dominio DuckDNS configurado apuntando a la IP de la VM
- Docker y Docker Compose instalados

```bash
# Instalar Docker en Ubuntu 22.04
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER
sudo apt install docker-compose-plugin -y
```

### 2. Clonar y configurar variables

```bash
git clone https://github.com/jsys4d/nextcloud-oci-deploy.git
cd nextcloud-oci-deploy/docker
cp .env.example .env
nano .env  # Rellenar con tus valores reales
```

### 3. Levantar el stack

```bash
docker compose up -d
docker compose ps        # Verificar que ambos contenedores están Up
docker compose logs -f   # Seguir logs en tiempo real
```

### 4. SSL con Certbot

```bash
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d tudominio.duckdns.org
# Renovación automática ya configurada por certbot en /etc/cron.d/
```

### 5. Copiar configuración Nginx

```bash
sudo cp nginx/nextcloud.conf /etc/nginx/sites-available/nextcloud
# Editar el dominio en el archivo
sudo nano /etc/nginx/sites-available/nextcloud
sudo ln -s /etc/nginx/sites-available/nextcloud /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

### 6. Firewall y hardening

```bash
sudo bash scripts/firewall-setup.sh
bash scripts/nextcloud-hardening.sh
```

### 7. DuckDNS cron (renovación IP dinámica)

```bash
sudo cp scripts/duckdns-renew.sh /opt/scripts/
sudo chmod +x /opt/scripts/duckdns-renew.sh
# Añadir a crontab:
(crontab -l; echo "*/5 * * * * /opt/scripts/duckdns-renew.sh >> /var/log/duckdns.log 2>&1") | crontab -
```

---

## 🔒 Seguridad implementada

- [x] HTTPS forzado con redirección HTTP → HTTPS
- [x] TLS 1.2/1.3 únicamente
- [x] Headers de seguridad (HSTS, X-Frame-Options, etc.)
- [x] UFW con política deny-by-default
- [x] Enumeración de usuarios desactivada
- [x] Federación externa desactivada
- [x] Cuotas de almacenamiento por usuario
- [x] Retención papelera 60 días
- [ ] Fail2ban (pendiente)
- [ ] 2FA/TOTP (pendiente)
- [ ] Docker + Nginx persistentes tras reboot (pendiente)

---

## 🏛️ Arquitectura

```
Internet
    │
    ▼
DuckDNS (nexycloud.duckdns.org)
    │ DNS dinámico → IP pública Oracle
    ▼
Oracle Cloud VM (Ubuntu 22.04)
    │
    ├── UFW Firewall (22, 80, 443)
    │
    ├── Nginx (reverse proxy + SSL termination)
    │       │
    │       └── proxy_pass → localhost:80
    │
    └── Docker Compose
            ├── nextcloud-app (Nextcloud 28) :80
            └── nextcloud-db  (MariaDB 10.11)
```

---

## 📋 Comandos útiles

```bash
# Ver estado de contenedores
docker compose ps

# Entrar al contenedor de Nextcloud
docker exec -it nextcloud-app bash

# Ejecutar comandos occ (admin CLI)
docker exec -u www-data nextcloud-app php occ status

# Ver logs de un contenedor específico
docker compose logs nextcloud
docker compose logs db

# Reiniciar stack completo
docker compose down && docker compose up -d

# Backup manual de datos
docker run --rm \
  -v nextcloud_data:/data \
  -v $(pwd)/backup:/backup \
  alpine tar czf /backup/nextcloud-$(date +%Y%m%d).tar.gz /data
```

---

## 🔧 Resolución de problemas conocidos

**Puerto 8080 bloqueado en Oracle:** El hypervisor de OCI bloquea el 8080 a nivel de red aunque esté abierto en Security Lists y UFW. Solución: usar puerto 80 directamente.

**Nginx en conflicto con Docker:** Si Nginx está instalado como servicio systemd y Docker también usa el 80, hay conflicto. Solución: `sudo systemctl disable nginx` y dejar que Docker gestione el puerto, o usar Nginx solo como proxy (recomendado).

**Proceso apt congelado al 99%:** Puede ocurrir en VMs con poca RAM durante actualizaciones de `libc-bin`. Solución: reinicio forzado desde Oracle Console.

**Error trusted_domains:** Si Nextcloud devuelve error de dominio no autorizado, añadir via occ:
```bash
docker exec -u www-data nextcloud-app php occ config:system:set trusted_domains 1 --value="tudominio.duckdns.org"
```

---

## 📚 Referencias

- [Nextcloud Docker Hub](https://hub.docker.com/_/nextcloud)
- [Oracle Cloud Free Tier](https://www.oracle.com/cloud/free/)
- [DuckDNS](https://www.duckdns.org/)
- [Certbot](https://certbot.eff.org/)

---

*Proyecto desarrollado como parte del CFGM SMR — CESUR Zaragoza (2024-2025)*
