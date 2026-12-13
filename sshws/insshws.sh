#!/bin/bash
file_path="/etc/handeling"
if [ ! -f "$file_path" ]; then
  echo -e "Warung VPN Connected\nGreen" | tee "$file_path" > /dev/null
elif [ ! -s "$file_path" ]; then
  echo -e "SPS Server Connected\nGreen" | tee "$file_path" > /dev/null
fi

apt-get update -y && apt-get install -y python3 curl wget

wget -q -O /usr/local/bin/ws-ssh.py "https://raw.githubusercontent.com/FaturRoh2112/vip/main/sshws/ws-ssh.py"
chmod +x /usr/local/bin/ws-ssh.py

cat <<'END' > /etc/systemd/system/ws.service
[Unit]
Description=Proxy WebSocket SSH By Fathurrohmaan
Documentation=https://t.me/fathurrohmaan
After=network.target nss-lookup.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /usr/local/bin/ws-ssh.py
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
END

systemctl daemon-reload
systemctl enable ws
systemctl restart ws
