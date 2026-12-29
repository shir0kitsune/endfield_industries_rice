#!/bin/bash

# Защита от двойного срабатывания (debounce 100 мс)
LOCKFILE="/tmp/camera-toggle.lock"
NOW=$(date +%s%N)
if [ -f "$LOCKFILE" ]; then
    LAST=$(cat "$LOCKFILE" 2>/dev/null || echo 0)
    if [ $(( NOW - LAST )) -lt 100000000 ]; then
        exit 0
    fi
fi
echo "$NOW" > "$LOCKFILE"

USB_DEV="1-9"
LED="/sys/class/leds/asus::camera/brightness"

if [ -e "/sys/bus/usb/drivers/usb/$USB_DEV" ]; then
    # Принудительно отключаем USB-устройство камеры (работает даже во время трансляции)
    echo "$USB_DEV" > /sys/bus/usb/drivers/usb/unbind
    [ -f "$LED" ] && echo 1 > "$LED"
    echo "off"
else
    # Подключаем USB-устройство камеры обратно
    echo "$USB_DEV" > /sys/bus/usb/drivers/usb/bind
    [ -f "$LED" ] && echo 0 > "$LED"
    echo "on"
fi
