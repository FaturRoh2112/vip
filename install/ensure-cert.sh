#!/bin/bash
mkdir -p /etc/xray
DOMAIN=$(cat /etc/xray/domain 2>/dev/null | tr -d '[:space:]')
[ -z "$DOMAIN" ] && DOMAIN="localhost"

if [ ! -s /etc/xray/xray.crt ] || [ ! -s /etc/xray/xray.key ]; then
    openssl req -x509 -nodes -days 3650 -newkey rsa:2048 \
        -keyout /etc/xray/xray.key \
        -out /etc/xray/xray.crt \
        -subj "/C=ID/ST=Banten/L=Serang/O=VPN/CN=${DOMAIN}" >/dev/null 2>&1
    chmod 644 /etc/xray/xray.crt
    chmod 600 /etc/xray/xray.key
fi

cat /etc/xray/xray.crt /etc/xray/xray.key 2>/dev/null > /etc/haproxy/cert.pem 2>/dev/null || true
cat /etc/xray/xray.crt /etc/xray/xray.key 2>/dev/null > /root/cert.pem 2>/dev/null || true
