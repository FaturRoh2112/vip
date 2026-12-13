# ZIV VPN Autoscript

Repository autoscript untuk deployment layanan SSH, Xray (VMess / VLESS / Trojan / Shadowsocks), SlowDNS, dan bot Telegram.

### Install Script
```bash
apt update -y && apt install -y bzip2 gzip wget init coreutils openssl git screen curl jq && wget -q https://raw.githubusercontent.com/FaturRoh2112/ziv-vpn/main/setup.sh && chmod +x setup.sh && screen -S install ./setup.sh
```

### Update Script
```bash
wget -q https://raw.githubusercontent.com/FaturRoh2112/ziv-vpn/main/menu/update.sh && chmod +x update.sh && ./update.sh
```
