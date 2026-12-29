#!/bin/bash
set -e
REPO="$HOME/dotfiles"

echo "==> Сбор универсальных конфигов из ~/.config..."
CONFIGS=(
    "niri"
    "noctalia"
    "alacritty"
    "rofi"
    "fastfetch"
    "yazi"
    "btop"
    "gtk-3.0"
    "gtk-4.0"
    "qt6ct"
    "qt5ct"
    "fontconfig"
)

for dir in "${CONFIGS[@]}"; do
    if [ -d "$HOME/.config/$dir" ]; then
        rm -rf "$REPO/config/$dir"
        cp -r "$HOME/.config/$dir" "$REPO/config/"
    fi
done

[ -f "$HOME/.config/starship.toml" ] && cp "$HOME/.config/starship.toml" "$REPO/config/"
[ -f "$HOME/.config/darklyrc" ] && cp "$HOME/.config/darklyrc" "$REPO/config/"
[ -f "$HOME/.config/chrome-flags.conf" ] && cp "$HOME/.config/chrome-flags.conf" "$REPO/config/"
[ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$REPO/zshrc"

echo "==> Сбор пользовательских скриптов..."
mkdir -p "$REPO/local-bin"
[ -f "$HOME/.local/bin/sync-darkly.sh" ] && cp "$HOME/.local/bin/sync-darkly.sh" "$REPO/local-bin/"
if [ -d "$HOME/.local/share/nautilus/scripts" ]; then
    mkdir -p "$REPO/nautilus-scripts"
    cp -r "$HOME/.local/share/nautilus/scripts/"* "$REPO/nautilus-scripts/" 2>/dev/null || true
fi

echo "==> Очистка hardware-специфичных строк в копии репозитория..."
# Убираем строку CHASSIS из копии fastfetch в репозитории (на самом ноутбуке она остаётся)
python3 -c '
import json, os
p = os.path.expanduser("~/dotfiles/config/fastfetch/config.jsonc")
if os.path.exists(p):
    with open(p, "r") as f:
        data = json.load(f)
    data["modules"] = [m for m in data.get("modules", []) if m.get("key") != "CHASSIS"]
    with open(p, "w") as f:
        json.dump(data, f, indent=4)
'

echo "==> Сохранение обоев и SVG-логотипа..."
mkdir -p "$REPO/wallpapers"
cp "$HOME/Pictures/Wallpapers/endfield-4k.png" "$REPO/wallpapers/" 2>/dev/null || true
cp "$HOME/Pictures/Wallpapers/endfield-industries.svg" "$REPO/wallpapers/" 2>/dev/null || true

# Выгрузка списков установленных пакетов
pacman -Qqen > "$REPO/pkglist-official.txt"
pacman -Qqem > "$REPO/pkglist-aur.txt"

echo "==> Готово! Универсальный райс сохранён в $REPO"
