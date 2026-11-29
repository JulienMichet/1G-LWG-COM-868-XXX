#!/bin/bash
# Reset the SX1301 (wired to RPi GPIO25, header pin 22) with libgpiod v2 (sysfs GPIO is gone on recent kernels).
# Pulse high for 0.2 s then release, like the original sysfs script did.
PIN=${1:-25}
if command -v gpioset >/dev/null 2>&1; then
    timeout 0.3 gpioset -c gpiochip0 "$PIN=1"
    timeout 0.3 gpioset -c gpiochip0 "$PIN=0"
else
    echo "$PIN" > /sys/class/gpio/export
    echo out > /sys/class/gpio/gpio$PIN/direction
    echo 1 > /sys/class/gpio/gpio$PIN/value; sleep 0.2
    echo 0 > /sys/class/gpio/gpio$PIN/value
    echo "$PIN" > /sys/class/gpio/unexport
fi
sleep 0.2
exit 0
