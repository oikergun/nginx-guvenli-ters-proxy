#!/bin/bash

set -e

mkdir -p /etc/nginx/ssl
umask 077

openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/reverse-proxy.key \
    -out /etc/nginx/ssl/reverse-proxy.crt \
    -subj "/C=TR/O=ReverseProxyProject/CN=localhost" \
    -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"

chmod 600 /etc/nginx/ssl/reverse-proxy.key
chmod 644 /etc/nginx/ssl/reverse-proxy.crt

echo "[OK] SSL certificate generated."
