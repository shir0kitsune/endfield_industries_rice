#!/bin/bash

# Защита от двойного срабатывания (debounce 200 мс)
LOCKFILE="/tmp/touchpad-toggle.lock"
NOW=$(date +%s%N)
if [ -f "$LOCKFILE" ]; then
    LAST=$(cat "$LOCKFILE" 2>/dev/null || echo 0)
    if [ $(( NOW - LAST )) -lt 200000000 ]; then
        exit 0
    fi
fi
echo "$NOW" > "$LOCKFILE"

CONF="$HOME/.config/niri/touchpad.kdl"

if [ ! -f "$CONF" ]; then
    exit 1
fi

# Проверяем, есть ли строка 'off' в конфиге тачпада
if grep -qE '^[[:space:]]*off[[:space:]]*$' "$CONF"; then
    # Удаляем 'off' -> тачпад включается
    sed -i '/^[[:space:]]*off[[:space:]]*$/d' "$CONF"
    noctalia msg osd-show '{"icon":"pointer","value":"Тачпад включён"}'
else
    # Добавляем 'off' после строки 'touchpad {' -> тачпад выключается
    sed -i '/touchpad[[:space:]]*{/a \        off' "$CONF"
    noctalia msg osd-show '{"icon":"pointer-off","value":"Тачпад выключен","inactive":true}'
fi
