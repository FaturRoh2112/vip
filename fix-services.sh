#!/bin/bash
mkdir -p /var/log/xray
chmod -R 777 /var/log/xray
touch /var/log/xray/access.log /var/log/xray/error.log
chmod 666 /var/log/xray/*.log

if [ -f /root/repo-vip/custom-bin/menu ]; then
  cp -f /root/repo-vip/custom-bin/menu /usr/local/sbin/menu
  chmod +x /usr/local/sbin/menu
fi

if [ -f /root/repo-vip/custom-bin/run ]; then
  cp -f /root/repo-vip/custom-bin/run /usr/local/sbin/run
  chmod +x /usr/local/sbin/run
fi

systemctl daemon-reload
systemctl enable xray server-sldns.service haproxy 2>/dev/null || true
systemctl restart xray server-sldns.service haproxy 2>/dev/null || true
