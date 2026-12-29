#!/bin/bash

# Защита от двойного срабатывания (debounce 100 мс)
LOCKFILE="/tmp/mic-toggle.lock"
NOW=$(date +%s%N)
if [ -f "$LOCKFILE" ]; then
    LAST=$(cat "$LOCKFILE" 2>/dev/null || echo 0)
    if [ $(( NOW - LAST )) -lt 100000000 ]; then
        exit 0
    fi
fi
echo "$NOW" > "$LOCKFILE"

LED="/sys/class/leds/platform::micmute/brightness"

# Переключаем микрофон в PipeWire
wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle

# Проверяем текущее состояние и обновляем светодиод + OSD Noctalia v5
if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q "\[MUTED\]"; then
    [ -w "$LED" ] && echo 1 > "$LED"
    noctalia msg osd-show '{"icon":"microphone-off","value":"Микрофон выключен","inactive":true}'
else
    [ -w "$LED" ] && echo 0 > "$LED"
    VOL=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | awk '{print int($2 * 100)}')
    noctalia msg osd-show "{\"icon\":\"microphone\",\"value\":\"Микрофон: ${VOL}%\"}"
fi
