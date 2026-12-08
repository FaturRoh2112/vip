#!/bin/bash
mkdir -p /var/log/xray /usr/local/etc/xray /etc/haproxy /etc/nginx/conf.d /etc/systemd/system
chmod -R 777 /var/log/xray
touch /var/log/xray/access.log /var/log/xray/error.log
chmod 666 /var/log/xray/*.log

if [ -d /root/vip_src ]; then
  [ -f /root/vip_src/install/haproxy.cfg ] && cp -f /root/vip_src/install/haproxy.cfg /etc/haproxy/haproxy.cfg
  [ -f /root/vip_src/install/xray.conf ] && cp -f /root/vip_src/install/xray.conf /etc/nginx/conf.d/xray.conf
  [ -f /root/vip_src/slowdns/server-sldns.service ] && cp -f /root/vip_src/slowdns/server-sldns.service /etc/systemd/system/server-sldns.service
  NS_DOM=$(cat /etc/nsdomain/nsdomain.txt /etc/xray/nsdomain /root/nsdomain 2>/dev/null | head -n 1); [ -n "$NS_DOM" ] && sed -i "s/__NS_DOMAIN__/$NS_DOM/g" /etc/systemd/system/server-sldns.service
  [ -f /root/vip_src/custom-bin/menu ] && cp -f /root/vip_src/custom-bin/menu /usr/local/sbin/menu && chmod +x /usr/local/sbin/menu
  [ -f /root/vip_src/custom-bin/run ] && cp -f /root/vip_src/custom-bin/run /usr/local/sbin/run && chmod +x /usr/local/sbin/run
fi

if [ -f /etc/xray/config.json ] && [ ! -f /usr/local/etc/xray/config.json ]; then
  cp -f /etc/xray/config.json /usr/local/etc/xray/config.json
fi
chown -R xray:xray /usr/local/etc/xray 2>/dev/null || true
chmod 644 /usr/local/etc/xray/config.json 2>/dev/null || true

iptables -t nat -C PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null || iptables -t nat -A PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300

systemctl stop apache2 2>/dev/null || true
systemctl disable apache2 2>/dev/null || true

systemctl daemon-reload
systemctl enable xray server-sldns.service haproxy nginx 2>/dev/null || true
systemctl restart xray server-sldns.service haproxy nginx 2>/dev/null || true
