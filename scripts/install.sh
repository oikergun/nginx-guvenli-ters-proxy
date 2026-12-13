#!/bin/bash

set -e

cd "$(dirname "$0")/.."

if [ "$EUID" -ne 0 ]; then
    echo "Please run this script as root."
    exit 1
fi

echo "[1/6] Installing packages..."

apt update
apt install -y nginx python3 curl openssl apache2-utils

echo "[2/6] Generating SSL certificate..."

if [ ! -f /etc/nginx/ssl/reverse-proxy.crt ] ||
   [ ! -f /etc/nginx/ssl/reverse-proxy.key ]; then
    bash scripts/generate-ssl.sh
fi

echo "[3/6] Configuring authentication..."

if [ ! -f /etc/nginx/.htpasswd ]; then
    htpasswd -cB /etc/nginx/.htpasswd proxyadmin
fi

chown root:www-data /etc/nginx/.htpasswd
chmod 640 /etc/nginx/.htpasswd

echo "[4/6] Installing error pages..."

mkdir -p /var/www/reverse-proxy/errors
chmod 755 /var/www/reverse-proxy
chmod 755 /var/www/reverse-proxy/errors

cp errors/*.html /var/www/reverse-proxy/errors/
chmod 644 /var/www/reverse-proxy/errors/*.html

echo "[5/6] Configuring NGINX..."

backup="/etc/nginx/backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup"

cp -a /etc/nginx/sites-available "$backup/"
cp -a /etc/nginx/sites-enabled "$backup/"
cp -a /etc/nginx/conf.d "$backup/"

cp nginx/reverse-proxy.conf \
    /etc/nginx/sites-available/reverse-proxy

cp nginx/rate-limit.conf \
    /etc/nginx/conf.d/rate-limit.conf

rm -f /etc/nginx/sites-enabled/default

ln -sfn /etc/nginx/sites-available/reverse-proxy \
    /etc/nginx/sites-enabled/reverse-proxy

echo "[6/6] Validating NGINX..."

nginx -t

systemctl enable --now nginx
systemctl reload nginx

echo "[OK] Installation completed."
echo "Start backends using scripts/start-services.sh"
echo "NGINX backup: $backup"
