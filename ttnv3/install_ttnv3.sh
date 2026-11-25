#!/bin/bash
# Installs the Semtech UDP packet forwarder configured for The Things Stack v3 (eu1, port 1700).
set -e
[ "$UID" = 0 ] || { echo "ERROR: run as root"; exit 1; }
SRC="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR=/opt/ttnv3
apt-get install -y git build-essential gpiod
mkdir -p $INSTALL_DIR/bin
cd $INSTALL_DIR
for r in lora_gateway packet_forwarder; do
    if [ -d $r ]; then git -C $r pull; else git clone https://github.com/JulienMichet/$r.git; fi
done
make -C lora_gateway
make -C packet_forwarder
cp packet_forwarder/lora_pkt_fwd/lora_pkt_fwd bin/
cp "$SRC"/{start.sh,reset_lgw.sh,update_gwid.sh,global_conf.json} bin/
[ -f bin/local_conf.json ] || cp "$SRC"/local_conf.json bin/
chmod +x bin/*.sh
cp "$SRC"/ttnv3.service /etc/systemd/system/
systemctl daemon-reload
echo "Done. Enable SPI (raspi-config), then: systemctl enable --now ttnv3"
echo "Register the gateway EUI (see bin/local_conf.json after first start) on eu1.cloud.thethings.network."
