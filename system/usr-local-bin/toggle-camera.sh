#!/bin/bash

STATE=$(sudo /usr/local/bin/toggle-camera-hw.sh)

if [ "$STATE" = "off" ]; then
    noctalia msg osd-show '{"icon":"camera-off","value":"Камера выключена","inactive":true}'
elif [ "$STATE" = "on" ]; then
    noctalia msg osd-show '{"icon":"camera","value":"Камера включена"}'
fi
