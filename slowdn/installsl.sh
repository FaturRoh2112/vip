#!/bin/bash
set -e

mkdir -p /etc/slowdns /etc/nsdomain
cd /etc/slowdns

DOMAIN=$(cat /etc/xray/domain 2>/dev/null || cat /root/domain 2>/dev/null || true)
if [ -z "$DOMAIN" ]; then
  echo "Domain tidak ditemukan di /etc/xray/domain atau /root/domain"
  exit 1
fi

NSDOMAIN="ns-${DOMAIN}"
echo "$NSDOMAIN" > /etc/slowdns/nsdomain
echo "$NSDOMAIN" > /etc/nsdomain/nsdomain 2>/dev/null || true

if [ ! -x /etc/slowdns/dnstt-server ]; then
  wget -q -O /etc/slowdns/dnstt-server "https://raw.githubusercontent.com/FaturRoh2112/vip/main/slowdn/dnstt-server"
  chmod +x /etc/slowdns/dnstt-server
fi

if [ ! -f /etc/slowdns/server.key ] || [ ! -f /etc/slowdns/server.pub ]; then
  /etc/slowdns/dnstt-server -gen-key -privkey-file /etc/slowdns/server.key -pubkey-file /etc/slowdns/server.pub
  chmod 600 /etc/slowdns/server.key
  chmod 644 /etc/slowdns/server.pub
fi

cat <<EOF > /etc/systemd/system/server-sldns.service
[Unit]
Description=SlowDNS Server
After=network.target

[Service]
Type=simple
ExecStart=/etc/slowdns/dnstt-server -udp :5300 -privkey-file /etc/slowdns/server.key ${NSDOMAIN} 127.0.0.1:143
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target

if ! iptables -t nat -C PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null; then
  iptables -t nat -A PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
fi

systemctl daemon-reload
systemctl enable server-sldns.service
systemctl restart server-sldns.service
