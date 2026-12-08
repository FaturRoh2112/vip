#!/bin/bash
export DEBIAN_FRONTEND=noninteractive

mkdir -p /var/log/xray
chmod -R 777 /var/log/xray
touch /var/log/xray/access.log /var/log/xray/error.log
chmod 666 /var/log/xray/*.log

[ -f /root/vip_src/fix-services.sh ] && bash /root/vip_src/fix-services.sh
rm -rf /root/vip_src
git clone https://github.com/FaturRoh2112/vip.git /root/vip_src
if [ ! -d "/root/vip_src" ]; then
    echo "Gagal mengunduh repository GitHub. Pastikan repo publik dan koneksi internet VPS normal."
    exit 1
fi
REPO="file:///root/vip_src/"

sysctl -w net.ipv6.conf.all.disable_ipv6=1 >/dev/null 2>&1
sysctl -w net.ipv6.conf.default.disable_ipv6=1 >/dev/null 2>&1

function CEKIP () {
    domain
    Pasang
}

clear
red='\e[1;31m'
green='\e[0;32m'
yell='\e[1;33m'
tyblue='\e[1;36m'
NC='\033[0m'
purple() { echo -e "\\033[35;1m${*}${NC}"; }
tyblue() { echo -e "\\033[36;1m${*}${NC}"; }
yellow() { echo -e "\\033[33;1m${*}${NC}"; }
green() { echo -e "\\033[32;1m${*}${NC}"; }
red() { echo -e "\\033[31;1m${*}${NC}"; }

cd /root
if [ "${EUID}" -ne 0 ]; then
    echo "You need to run this script as root"
    exit 1
fi
if [ "$(systemd-detect-virt)" == "openvz" ]; then
    echo "OpenVZ is not supported"
    exit 1
fi

localip=$(hostname -I | cut -d\  -f1)
hst=( `hostname` )
dart=$(cat /etc/hosts | grep -w `hostname` | awk '{print $2}')
if [[ "$hst" != "$dart" ]]; then
    echo "$localip $(hostname)" >> /etc/hosts
fi

secs_to_human() {
    echo "Installation time : $(( ${1} / 3600 )) hours $(( (${1} / 60) % 60 )) minute's $(( ${1} % 60 )) seconds"
}

mkdir -p /etc/xray
mkdir -p /var/lib/ >/dev/null 2>&1
echo "IP=" >> /var/lib/ipvps.conf

clear
echo -e "${green}┌──────────────────────────────────────────┐${NC}"
echo -e "${green}│              MASUKKAN NAMA KAMU          │${NC}"
echo -e "${green}└──────────────────────────────────────────┘${NC}"
echo " "
until [[ $name =~ ^[a-zA-Z0-9_.-]+$ ]]; do
    read -rp "Masukan Nama Kamu Disini tanpa spasi : " -e name
done
echo "FATHUR ROHMAN" > /etc/xray/username
echo ""
clear
author=$name
echo "${name}" > /etc/hostname
echo ""
echo ""

function domain(){
    fun_bar() {
        CMD[0]="$1"
        CMD[1]="$2"
        (
            [[ -e $HOME/fim ]] && rm $HOME/fim
            ${CMD[0]} -y >/dev/null 2>&1
            ${CMD[1]} -y >/dev/null 2>&1
            touch $HOME/fim
        ) >/dev/null 2>&1 &
        tput civis
        echo -ne "  \033[0;33mUpdate Domain.. \033[1;37m- \033[0;33m["
        while true; do
            for ((i = 0; i < 18; i++)); do
                echo -ne "\033[0;32m#"
                sleep 0.1s
            done
            [[ -e $HOME/fim ]] && rm $HOME/fim && break
            echo -e "\033[0;33m]"
            sleep 1s
            tput cuu1
            tput dl1
            echo -ne "  \033[0;33mUpdate Domain... \033[1;37m- \033[0;33m["
        done
        echo -e "\033[0;33m]\033[1;37m -\033[1;32m Succes !\033[1;37m"
        tput cnorm
    }
    res1() {
        cp -f /root/vip_src/install/pointing.sh . && chmod +x pointing.sh && ./pointing.sh
        clear
    }
    clear
    cd
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│ \033[1;37mPlease select a your Choice to Set Domain${green}│${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│  [ 1 ]  \033[1;37mDomain kamu sendiri        ${NC}"
    echo -e "${green}│  "
    echo -e "${green}│  [ 2 ]  \033[1;37mDomain Yang Punya Script      ${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    until [[ $domain =~ ^[12]+$ ]]; do
        read -p "   Please select numbers 1 atau 2 : " domain
    done
    if [[ $domain == "1" ]]; then
        clear
        echo -e "${green}┌──────────────────────────────────────────┐${NC}"
        echo -e "${green}│              \033[1;37mTERIMA KASIH                ${green}│${NC}"
        echo -e "${green}│         \033[1;37mSUDAH MENGGUNAKAN SCRIPT         ${green}│${NC}"
        echo -e "${green}│                \033[1;37mDARI SAYA                 ${green}│${NC}"
        echo -e "${green}└──────────────────────────────────────────┘${NC}"
        echo " "
        until [[ $dnss =~ ^[a-zA-Z0-9_.-]+$ ]]; do
            read -rp "Masukan domain kamu Disini : " -e dnss
        done

        rm -rf /etc/v2ray /etc/nsdomain /etc/per
        mkdir -p /etc/xray /etc/v2ray /etc/nsdomain
        touch /etc/xray/domain /etc/v2ray/domain /etc/xray/slwdomain /etc/v2ray/scdomain
        echo "$dnss" > /root/domain
        echo "$dnss" > /root/scdomain
        echo "$dnss" > /etc/xray/scdomain
        echo "$dnss" > /etc/v2ray/scdomain
        echo "$dnss" > /etc/xray/domain
        echo "$dnss" > /etc/v2ray/domain
        echo "IP=$dnss" > /var/lib/ipvps.conf
        echo ""
        clear
    fi
    if [[ $domain == "2" ]]; then
        echo -e "${green}┌──────────────────────────────────────────┐${NC}"
        echo -e "${green}│  \033[1;37mContoh subdomain xxx.rohmaan.my.id        ${green}${NC}"
        echo -e "${green}│    \033[1;37mxxx jadi subdomain kamu               ${green}${NC}"
        echo -e "${green}└──────────────────────────────────────────┘${NC}"
        echo " "
        until [[ $dn1 =~ ^[a-zA-Z0-9_.-]+$ ]]; do
            read -rp "Masukan subdomain kamu Disini tanpa spasi : " -e dn1
        done

        rm -rf /etc/v2ray /etc/nsdomain /etc/per
        mkdir -p /etc/xray /etc/v2ray /etc/nsdomain
        touch /etc/xray/domain /etc/v2ray/domain /etc/xray/slwdomain /etc/v2ray/scdomain
        echo "$dn1" > /root/domain
        echo "$dn1" > /root/scdomain
        echo "$dn1" > /etc/xray/scdomain
        echo "$dn1" > /etc/v2ray/scdomain
        echo "$dn1" > /etc/xray/domain
        echo "$dn1" > /etc/v2ray/domain
        echo "IP=$dn1" > /var/lib/ipvps.conf
        echo ""
        clear
        cd
        sleep 1
        fun_bar 'res1'
        clear
    fi
}

function Pasang(){
    cd
    cp -f /root/vip_src/tools.sh . &> /dev/null
    chmod +x tools.sh
    ./tools.sh
    clear
    start=$(date +%s)
    ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
    apt-get install -y git curl python3 unzip >/dev/null 2>&1
}

function Installasi(){
    fun_bar() {
        CMD[0]="$1"
        CMD[1]="$2"
        (
            [[ -e $HOME/fim ]] && rm -f $HOME/fim
            ${CMD[0]} -y >/dev/null 2>&1
            ${CMD[1]} -y >/dev/null 2>&1
            touch $HOME/fim
        ) >/dev/null 2>&1 &

        tput civis
        echo -ne "  \033[0;33mLagi Menginstal File \033[1;37m- \033[0;33m["
        while true; do
            for ((i = 0; i < 18; i++)); do
                echo -ne "\033[0;32m#"
                sleep 0.1
            done
            if [[ -e $HOME/fim ]]; then
                rm -f $HOME/fim
                break
            fi
            echo -e "\033[0;33m]"
            sleep 1
            tput cuu1
            tput dl1
            echo -ne "  \033[0;33mLagi Menginstal File \033[1;37m- \033[0;33m["
        done
        echo -e "\033[0;33m]\033[1;37m -\033[1;32m Succes !\033[1;37m"
        tput cnorm
    }

    res2() { cp -f /root/vip_src/install/ssh-vpn.sh . && chmod +x ssh-vpn.sh && ./ssh-vpn.sh; clear; }
    res3() { cp -f /root/vip_src/install/ins-xray.sh . && chmod +x ins-xray.sh && ./ins-xray.sh; clear; }
    res4() { cp -f /root/vip_src/sshws/insshws.sh . && chmod +x insshws.sh && ./insshws.sh; clear; }
    res5() { cp -f /root/vip_src/install/set-br.sh . && chmod +x set-br.sh && ./set-br.sh; clear; }
    res6() { cp -f /root/vip_src/sshws/ohp.sh . && chmod +x ohp.sh && ./ohp.sh; clear; }
    res7() { cp -f /root/vip_src/menu/update.sh . && chmod +x update.sh && ./update.sh; clear; }
    res8() { cp -f /root/vip_src/slowdns/installsl.sh . && chmod +x installsl.sh && ./installsl.sh; clear; }
    res9() { cp -f /root/vip_src/install/udp-custom.sh . && chmod +x udp-custom.sh && ./udp-custom.sh; clear; }

    OS_ID=$(grep -w ID /etc/os-release | head -n1 | cut -d= -f2 | tr -d '"')
    OS_NAME=$(grep -w PRETTY_NAME /etc/os-release | head -n1 | cut -d= -f2 | tr -d '"')

    if [[ "$OS_ID" == "ubuntu" ]]; then
        echo -e "${green}Setup For OS Is ${OS_NAME}${NC}"
        setup_ubuntu
    elif [[ "$OS_ID" == "debian" ]]; then
        echo -e "${green}Setup For OS Is ${OS_NAME}${NC}"
        setup_debian
    else
        echo -e "Your OS Is Not Supported (${yell}${OS_NAME}${NC})"
    fi
}

function setup_debian(){
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│      PROCESS INSTALLED SSH & OPENVPN     │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    fun_bar 'res2'
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           PROCESS INSTALLED XRAY         │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    fun_bar 'res3'
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│       PROCESS INSTALLED WEBSOCKET SSH    │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    fun_bar 'res4'
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│       PROCESS INSTALLED BACKUP MENU      │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    fun_bar 'res5'
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           PROCESS INSTALLED OHP          │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    fun_bar 'res6'
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           DOWNLOAD EXTRA MENU            │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    fun_bar 'res7'
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           DOWNLOAD SYSTEM                │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    fun_bar 'res8'
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           DOWNLOAD UDP CUSTOM            │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    fun_bar 'res9'
}

function setup_ubuntu(){
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│      PROCESS INSTALLED SSH & OPENVPN     │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    res2
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           PROCESS INSTALLED XRAY         │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    res3
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│       PROCESS INSTALLED WEBSOCKET SSH    │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    res4
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│       PROCESS INSTALLED BACKUP MENU      │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    res5
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           PROCESS INSTALLED OHP          │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    res6
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           DOWNLOAD EXTRA MENU            │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    res7
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           DOWNLOAD SYSTEM                │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    res8
    echo -e "${green}┌──────────────────────────────────────────┐${NC}"
    echo -e "${green}│           DOWNLOAD UDP CUSTOM            │${NC}"
    echo -e "${green}└──────────────────────────────────────────┘${NC}"
    res9
}

function iinfo(){
    if [ -f "/etc/bot/.bot.db" ]; then
        BOT_INFO=$(grep -E "^#bot#" /etc/bot/.bot.db | head -n1)
        KEY=$(echo "$BOT_INFO" | awk '{print $2}')
        CHATID=$(echo "$BOT_INFO" | awk '{print $3}')
    fi

    if [ -z "$KEY" ] || [ -z "$CHATID" ]; then
        return 0
    fi

    domain=$(cat /etc/xray/domain 2>/dev/null)
    TIMES="10"
    URL="https://api.telegram.org/bot${KEY}/sendMessage"
    ISP=$(cat /etc/xray/isp 2>/dev/null)
    CITY=$(cat /etc/xray/city 2>/dev/null)
    TIME=$(date +'%Y-%m-%d %H:%M:%S')
    MYIP=$(curl -sS ipv4.icanhazip.com)

    TEXT="
<code>────────────────────
⚡AUTOSCRIPT PREMIUM⚡
────────────────────
Owner    : ${author}
Domain   : ${domain}
IPVPS    : ${MYIP}
ISP      : ${ISP}
CITY     : ${CITY}
Time     : ${TIME}
────────────────────
 WARUNG VPN SCRIPT  
────────────────────
Automatic Notification from Github</code>"
    curl -s --max-time $TIMES -d "chat_id=${CHATID}&disable_web_page_preview=1&text=${TEXT}&parse_mode=html" "$URL" >/dev/null
}

NEW_FILE_MAX=65535
NF_CONNTRACK_MAX="net.netfilter.nf_conntrack_max=262144"
NF_CONNTRACK_TIMEOUT="net.netfilter.nf_conntrack_tcp_timeout_time_wait=30"
SYSCTL_CONF="/etc/sysctl.conf"

CURRENT_FILE_MAX=$(grep "^fs.file-max" "$SYSCTL_CONF" | awk '{print $3}' 2>/dev/null)
if [ "$CURRENT_FILE_MAX" != "$NEW_FILE_MAX" ]; then
    if grep -q "^fs.file-max" "$SYSCTL_CONF"; then
        sed -i "s/^fs.file-max.*/fs.file-max = $NEW_FILE_MAX/" "$SYSCTL_CONF" >/dev/null 2>&1
    else
        echo "fs.file-max = $NEW_FILE_MAX" >> "$SYSCTL_CONF" 2>/dev/null
    fi
fi
if ! grep -q "^net.netfilter.nf_conntrack_max" "$SYSCTL_CONF"; then
    echo "$NF_CONNTRACK_MAX" >> "$SYSCTL_CONF" 2>/dev/null
fi
if ! grep -q "^net.netfilter.nf_conntrack_tcp_timeout_time_wait" "$SYSCTL_CONF"; then
    echo "$NF_CONNTRACK_TIMEOUT" >> "$SYSCTL_CONF" 2>/dev/null
fi
sysctl -p >/dev/null 2>&1

CEKIP
systemctl stop apache2 2>/dev/null || true
systemctl disable apache2 2>/dev/null || true
apt-get purge -y apache2* >/dev/null 2>&1 || true

find /root/vip_src -type f -exec sed -i 's|http://install/|file:///root/vip_src/install/|g; s|https://install/|file:///root/vip_src/install/|g' {} +

Installasi

# Salin custom-bin setelah seluruh instalasi selesai agar tidak tertimpa update.sh
if [ -f /root/vip_src/custom-bin/menu ]; then
    cp -f /root/vip_src/custom-bin/menu /usr/local/sbin/menu && chmod +x /usr/local/sbin/menu
fi
if [ -f /root/vip_src/custom-bin/run ]; then
    cp -f /root/vip_src/custom-bin/run /usr/local/sbin/run && chmod +x /usr/local/sbin/run
fi

serverV=$(cat /root/vip_src/versi 2>/dev/null)
echo "$serverV" > /opt/.ver
echo "00" > /home/daily_reboot

cat> /root/.profile << END
if [ "$BASH" ]; then
    if [ -f ~/.bashrc ]; then
        . ~/.bashrc
    fi
fi
mesg n || true
clear
welcome
END
chmod 644 /root/.profile

rm -f /root/log-install.txt /etc/afak.conf >/dev/null 2>&1
history -c

cd
curl -sS ifconfig.me > /etc/myipvps
curl -s ipinfo.io/city?token=75082b4831f909 > /etc/xray/city
curl -s ipinfo.io/org?token=75082b4831f909 | cut -d " " -f 2-10 > /etc/xray/isp

# 1. Sinkronisasi otomatis Host SlowDNS ke semua path yang dibaca menu
NS_VAL=""
for f in /etc/xray/nsdomain /etc/xray/slwdomain /etc/slowdns/nsdomain /etc/nsdomain/nsdomain /root/nsdomain /etc/xray/dns; do
    if [ -s "$f" ]; then
        NS_VAL=$(tr -d ' \r\n' < "$f")
        [ -n "$NS_VAL" ] && break
    fi
done
if [ -n "$NS_VAL" ]; then
    mkdir -p /etc/xray /etc/slowdns /etc/nsdomain
    for f in /etc/xray/nsdomain /etc/xray/slwdomain /etc/slowdns/nsdomain /etc/nsdomain/nsdomain /root/nsdomain /etc/xray/dns; do
        echo "$NS_VAL" > "$f"
    done
fi

# 2. Pemulihan otomatis SSL, Nginx, dan pembersihan Apache2
systemctl stop apache2 2>/dev/null || true
systemctl disable apache2 2>/dev/null || true
apt-get purge -y apache2* >/dev/null 2>&1 || true

mkdir -p /etc/xray /var/log/xray /etc/nginx/conf.d /var/www/html
DOMAIN_NOW=$(cat /etc/xray/domain 2>/dev/null || echo "localhost")
if [ ! -s /etc/xray/xray.crt ] || [ ! -s /etc/xray/xray.key ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/xray/xray.key -out /etc/xray/xray.crt \
        -subj "/CN=${DOMAIN_NOW}" >/dev/null 2>&1 || true
fi
chmod 644 /etc/xray/xray.crt 2>/dev/null || true
chmod 600 /etc/xray/xray.key 2>/dev/null || true

if ! grep -q "events\s*{" /etc/nginx/nginx.conf 2>/dev/null; then
    cat > /etc/nginx/nginx.conf << 'EOF'
user www-data;
worker_processes auto;
pid /run/nginx.pid;
events {
    worker_connections 1024;
}
http {
    sendfile on;
    tcp_nopush on;
    types_hash_max_size 2048;
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log;
    include /etc/nginx/conf.d/*.conf;
}
EOF
fi
if [ ! -f /etc/nginx/conf.d/default.conf ]; then
    cat > /etc/nginx/conf.d/default.conf << 'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;
    root /var/www/html;
    index index.html;
}
EOF
fi

# 3. Pemulihan otomatis Xray
if ! command -v xray >/dev/null 2>&1 && [ ! -x /usr/local/bin/xray ]; then
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install >/dev/null 2>&1 || true
fi

if [ ! -s /etc/xray/config.json ]; then
    UUID_DEF=$(cat /proc/sys/kernel/random/uuid)
    cat > /etc/xray/config.json << EOF
{
  "log": {
    "access": "/var/log/xray/access.log",
    "error": "/var/log/xray/error.log",
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "port": 10000,
      "listen": "127.0.0.1",
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "${UUID_DEF}"
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {
          "path": "/vless"
        }
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom"
    }
  ]
}
EOF
fi

# 4. Aktifkan Dropbear di port 143 & 109 (agar tidak bentrok dengan OpenSSH 22)
if [ -f /etc/default/dropbear ]; then
    cat > /etc/default/dropbear << 'EOF'
NO_START=0
DROPBEAR_PORT=143
DROPBEAR_EXTRA_ARGS="-p 109"
DROPBEAR_BANNER="/etc/issue.net"
DROPBEAR_RECEIVE_WINDOW=65536
EOF
fi

# 5. Pastikan unit BadVPN 7100, 7200, 7300 valid dan tidak masked
BADVPN_BIN=$(command -v badvpn-udpgw 2>/dev/null || ls /usr/bin/badvpn-udpgw /usr/local/bin/badvpn-udpgw 2>/dev/null | head -n1)
if [ -n "$BADVPN_BIN" ]; then
    chmod +x "$BADVPN_BIN"
    for idx_port in "1:7100" "2:7200" "3:7300"; do
        IDX="${idx_port%%:*}"
        PRT="${idx_port##*:}"
        rm -f "/etc/systemd/system/badvpn${IDX}.service"
        cat > "/etc/systemd/system/badvpn${IDX}.service" << EOF
[Unit]
Description=BadVPN UDPGW Port ${PRT}
After=network.target

[Service]
Type=simple
ExecStart=${BADVPN_BIN} --listen-addr 127.0.0.1:${PRT} --max-clients 500
Restart=always
RestartSec=2

[Install]
WantedBy=multi-user.target
EOF
    done
fi

# 6. Aktifkan dan jalankan seluruh layanan inti di akhir instalasi
systemctl daemon-reload
for svc in ssh sshd dropbear stunnel4 nginx haproxy xray server-sldns udp-custom badvpn1 badvpn2 badvpn3; do
    systemctl unmask "$svc" >/dev/null 2>&1 || true
    systemctl enable "$svc" >/dev/null 2>&1 || true
    systemctl restart "$svc" >/dev/null 2>&1 || true
done

rm -f /root/tools.sh /root/setup.sh /root/pointing.sh /root/ssh-vpn.sh /root/ins-xray.sh /root/insshws.sh /root/set-br.sh /root/ohp.sh /root/update.sh /root/installsl.sh /root/udp-custom.sh >/dev/null 2>&1
[ -f /root/vip_src/fix-services.sh ] && bash /root/vip_src/fix-services.sh
rm -rf /root/vip_src

chmod 644 /usr/local/etc/xray/config.json 2>/dev/null || true
systemctl restart xray >/dev/null 2>&1 || true

secs_to_human "$(($(date +%s) - ${start}))" | tee -a log-install.txt
sleep 2
echo ""
cd
iinfo
echo -e "${green}┌────────────────────────────────────────────┐${NC}"
echo -e "${green}│  Install SCRIPT SELESAI..                  │${NC}"
echo -e "${green}└────────────────────────────────────────────┘${NC}"
echo ""
sleep 2
echo -e "[ ${yell}WARNING${NC} ] Do you want to reboot now ? (y/n)? "
read answer
if [ "$answer" == "${answer#[Yy]}" ]; then
    exit 0
else
    reboot
fi
