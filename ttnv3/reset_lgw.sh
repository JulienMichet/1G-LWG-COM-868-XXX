#!/bin/bash
# Reset the SX1301 (wired to RPi GPIO25, header pin 22).
# Uses libgpiod (sysfs GPIO is removed from recent kernels); falls back to sysfs on old ones.
PIN=${1:-25}
if command -v gpioset >/dev/null 2>&1; then
    CHIP=gpiochip0
    gpioset -t0 -c "$CHIP" "$PIN=1" 2>/dev/null || gpioset "$CHIP" "$PIN=1" --mode=time --sec=1
    sleep 0.1
    gpioset -c "$CHIP" "$PIN=0" -t0 2>/dev/null || gpioset "$CHIP" "$PIN=0" --mode=time --sec=1
else
    echo "$PIN" > /sys/class/gpio/export
    echo out > /sys/class/gpio/gpio$PIN/direction
    echo 1 > /sys/class/gpio/gpio$PIN/value; sleep 0.1
    echo 0 > /sys/class/gpio/gpio$PIN/value
    echo "$PIN" > /sys/class/gpio/unexport
fi
sleep 0.1
