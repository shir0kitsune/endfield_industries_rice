#!/bin/bash

# Защита от двойного срабатывания (debounce 500 мс)
LOCKFILE="/tmp/power-profile-switch.lock"
NOW=$(date +%s%N)
if [ -f "$LOCKFILE" ]; then
    LAST=$(cat "$LOCKFILE" 2>/dev/null || echo 0)
    if [ $(( NOW - LAST )) -lt 100000000 ]; then
        exit 0
    fi
fi
echo "$NOW" > "$LOCKFILE"

# Получаем текущий профиль
CURRENT=$(busctl get-property org.freedesktop.UPower.PowerProfiles /org/freedesktop/UPower/PowerProfiles org.freedesktop.UPower.PowerProfiles ActiveProfile | awk -F'"' '{print $2}')

# Определяем следующий профиль строго по порядку
case "$CURRENT" in
    "power-saver")
        NEXT="balanced"
        ;;
    "balanced")
        NEXT="performance"
        ;;
    "performance")
        NEXT="power-saver"
        ;;
esac

busctl set-property org.freedesktop.UPower.PowerProfiles \
    /org/freedesktop/UPower/PowerProfiles \
    org.freedesktop.UPower.PowerProfiles ActiveProfile s "$NEXT"
