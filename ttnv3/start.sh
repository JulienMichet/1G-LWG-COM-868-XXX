#!/bin/bash
# Reset the concentrator, derive the gateway EUI from eth0, wait for network, run the forwarder.
cd "$(dirname "$0")"
./reset_lgw.sh 25
./update_gwid.sh ./local_conf.json
until getent hosts eu1.cloud.thethings.network >/dev/null 2>&1; do
    echo "[1GATE] waiting for network..."; sleep 10
done
exec ./lora_pkt_fwd
