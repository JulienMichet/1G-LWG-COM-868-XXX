#!/bin/bash
# Builds a ready-to-flash Raspberry Pi OS Lite (armhf) image for the 1GATE LoRa gateway (RPi 3B + SX1301 HAT),
# forwarding to The Things Stack v3 (eu1). Run as root on an x86 Linux box.
# Needs: gcc-arm-linux-gnueabihf, xz, curl, losetup. Usage: ./build_image.sh WORKDIR PASSWORD_HASH [SSH_PUBKEY_FILE]
#   PASSWORD_HASH from: openssl passwd -6
set -euo pipefail
WORK=$(realpath "$1"); HASH=$2; KEY=${3:-}
HERE=$(cd "$(dirname "$0")/.." && pwd)          # repo root
SRC_ROOT=${SRC_ROOT:-$HERE/..}                  # dir containing lora_gateway/ and packet_forwarder/
BASE=https://downloads.raspberrypi.com/raspios_lite_armhf/images/raspios_lite_armhf-2026-10-06/2026-10-06-raspios-trixie-armhf-lite.img.xz
mkdir -p "$WORK" && cd "$WORK"
[ -f base.img.xz ] || { curl -o base.img.xz "$BASE"; echo "$(curl -s $BASE.sha256 | cut -d' ' -f1)  base.img.xz" | sha256sum -c; }
rm -rf src && mkdir src && cp -r "$SRC_ROOT"/lora_gateway "$SRC_ROOT"/packet_forwarder src/
make -C src/lora_gateway ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- >/dev/null
make -C src/packet_forwarder ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- >/dev/null
xz -dkc base.img.xz > 1gate-ttnv3.img
L=$(losetup -f --show -P 1gate-ttnv3.img)
trap 'umount m1 m2 2>/dev/null || true; losetup -d $L' EXIT
mkdir -p m1 m2; mount ${L}p1 m1; mount ${L}p2 m2
# application
D=m2/opt/ttnv3/bin; mkdir -p $D
cp src/packet_forwarder/lora_pkt_fwd/lora_pkt_fwd $D/
cp "$HERE"/ttnv3/{start.sh,reset_lgw.sh,update_gwid.sh,global_conf.json,local_conf.json} $D/
chmod +x $D/*.sh
cp "$HERE"/ttnv3/ttnv3.service m2/etc/systemd/system/
ln -sf /etc/systemd/system/ttnv3.service m2/etc/systemd/system/multi-user.target.wants/ttnv3.service
# boot: SPI/I2C on, first-boot setup through cloud-init
cat >> m1/config.txt <<'CFG'

[all]
dtparam=spi=on
dtparam=i2c_arm=on
enable_uart=1
CFG
cat > m1/user-data <<UD
#cloud-config
hostname: 1gate
manage_etc_hosts: true
timezone: Europe/Paris
ssh_pwauth: true
users:
  - name: ogate
    groups: [sudo, spi, i2c, gpio, dialout]
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash
    lock_passwd: false
    passwd: '$HASH'
$( [ -n "$KEY" ] && printf '    ssh_authorized_keys:\n      - %s\n' "$(cat "$KEY")" )
package_update: true
packages: [gpiod]
runcmd:
  - [systemctl, enable, --now, ssh]
  - [systemctl, restart, ttnv3]
UD
sync; echo "Built $WORK/1gate-ttnv3.img"
