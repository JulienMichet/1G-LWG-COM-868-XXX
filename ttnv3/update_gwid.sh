#!/bin/sh
# Set gateway_ID in the given JSON file to an EUI-64 built from the MAC of the first wired interface.
# Usage: ./update_gwid.sh ./local_conf.json
IF=$(ls /sys/class/net | grep -E '^(eth0|end0|enx)' | head -1)
MAC=$(tr -d ':' < /sys/class/net/$IF/address | tr 'a-f' 'A-F')
GWID="$(echo $MAC | cut -c1-6)FFFE$(echo $MAC | cut -c7-12)"
sed -i 's/\(^\s*"gateway_ID":\s*"\)[0-9A-Fa-f]\{16\}"/\1'"$GWID"'"/' "$1"
echo "gateway_ID=$GWID ($IF)"
