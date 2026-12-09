### INSTALL

apt update -y && apt install -y wget git screen curl jq && wget -q https://raw.githubusercontent.com/FaturRoh2112/vip/main/setup.sh && chmod +x setup.sh && screen -S install ./setup.sh

##$ install udp

wget -q https://github.com/zhets/project/raw/main/ssh/udp-custom.sh ; bash udp-custom.sh

wget -q https://github.com/Friendz99/project/raw/main/ssh/udp-custom.sh ; bash udp-custom.sh

### cek user udp

cd /root/udp

systemctl stop udp-custom

/root/udp/udp-custom server -exclude 1,54,55,1000,65535

##$ cek user udp

#!/bin/bash

cd /root/udp || exit 1 systemctl stop udp-custom || { echo "Failed to stop udp-custom service"; exit 1; }

echo "User Online UDP" /root/udp/udp-custom server --exclude 1,54,55,1000,65535 || { echo "Failed to run udp-custom server"; exit 1; } echo "Press any key to go back"

systemctl start udp-custom || { echo "Failed to start udp-custom service"; exit 1; }