# 1G-LWG-COM-868-XXX

Gateway LoRaWAN 1GATE Compact 868 MHz : Raspberry Pi 3B + carte concentrateur SX1301 (HAT « 1GATE LoRa Concentrator 100-00002-X02 », sans GPS).

## État

Version **TTN v3** (`ttnv3/`) testée sur le matériel d'origine (RPi 3B, Raspberry Pi OS Trixie) : démarrage, reset du concentrateur, SPI, réception LoRa et liaison avec The Things Stack (cluster eu1) validés. **L'émission (downlink / join) n'a pas encore été testée.**

Les dossiers `ttn/` (TTN v2, service arrêté), `loriot/` et `semtech/` sont conservés pour mémoire et ne sont pas maintenus.

## Matériel

| Élément | Valeur |
|---|---|
| Concentrateur | SX1301 + 2 × SX1257, 867,1 à 868,5 MHz (plan EU868) |
| Reset SX1301 | GPIO25 (broche 22), géré par libgpiod |
| Bus | SPI `/dev/spidev0.0`, I2C activé |
| GPS | absent |

## Installation sur un Raspberry Pi OS existant

```bash
sudo raspi-config nonint do_spi 0
sudo raspi-config nonint do_i2c 0
sudo reboot

git clone https://github.com/JulienMichet/1G-LWG-COM-868-XXX.git
cd 1G-LWG-COM-868-XXX/ttnv3
sudo ./install_ttnv3.sh
sudo systemctl enable --now ttnv3
journalctl -u ttnv3 -f
```

Le script installe `gpiod`, compile `lora_gateway` et `packet_forwarder` (forks JulienMichet) dans `/opt/ttnv3` et crée le service systemd `ttnv3`.

Au démarrage, `start.sh` remet à zéro le concentrateur, calcule le Gateway EUI à partir de l'adresse MAC (`xxxxxxFFFExxxxxx`, écrit dans `local_conf.json`), attend la résolution DNS de `eu1.cloud.thethings.network`, puis lance `lora_pkt_fwd`.

## Déclaration sur The Things Stack

1. Console eu1 : *Gateways → Register gateway*.
2. Gateway EUI : valeur `gateway_ID=...` affichée dans `journalctl -u ttnv3`.
3. Plan de fréquences : *Europe 863-870 MHz (SF9 for RX2)*.
4. La gateway passe en « Connected » en moins d'une minute.

## Mettre à jour après un `git pull`

Le service tourne depuis `/opt/ttnv3/bin` : recopier les fichiers modifiés (ex. `sudo cp start.sh /opt/ttnv3/bin/`) puis `sudo systemctl restart ttnv3`.

## Image prête à flasher

`image/build_image.sh` construit une image Raspberry Pi OS Lite (armhf) avec tout préinstallé et un premier démarrage géré par cloud-init (utilisateur, SSH, gpiod). Voir l'en-tête du script pour les paramètres (hash du mot de passe, clé SSH). À exécuter en root sur un Linux x86 avec `gcc-arm-linux-gnueabihf`.

## Dépannage

| Symptôme | Piste |
|---|---|
| `waiting for network` en boucle | DNS inaccessible (TTN ne répond pas au ping, ne pas s'en servir) |
| Erreur d'ouverture SPI | SPI non activé ou `/dev/spidev0.0` absent |
| Pas de paquets reçus | antenne SMA, reset GPIO25, plan de fréquences |
| Gateway « Disconnected » sur TTN | EUI différent de celui du log, port UDP 1700 bloqué |
