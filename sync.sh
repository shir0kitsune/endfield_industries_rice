#!/bin/bash
set -e
REPO="$HOME/dotfiles"

echo "==> Сбор пользовательских конфигов из ~/.config..."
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

echo "==> Сбор пользовательских скриптов и расширений..."
mkdir -p "$REPO/local-bin"
[ -f "$HOME/.local/bin/sync-darkly.sh" ] && cp "$HOME/.local/bin/sync-darkly.sh" "$REPO/local-bin/"
if [ -d "$HOME/.local/share/nautilus/scripts" ]; then
    mkdir -p "$REPO/nautilus-scripts"
    cp -r "$HOME/.local/share/nautilus/scripts/"* "$REPO/nautilus-scripts/" 2>/dev/null || true
fi

echo "==> Сбор системных скриптов и правил Vivobook X1502ZA..."
for script in set-tdp.sh cycle-power-profile.sh toggle-camera.sh toggle-camera-hw.sh toggle-touchpad.sh toggle-mic.sh; do
    [ -f "/usr/local/bin/$script" ] && cp "/usr/local/bin/$script" "$REPO/system/usr-local-bin/"
done

cp /etc/udev/rules.d/99-asus-*.rules "$REPO/system/etc-udev/" 2>/dev/null || true
[ -f /etc/sudoers.d/asus-hotkeys ] && sudo cp /etc/sudoers.d/asus-hotkeys "$REPO/system/etc-sudoers/" && sudo chown "$USER:$USER" "$REPO/system/etc-sudoers/asus-hotkeys"
[ -f /etc/tuned/ppd.conf ] && cp /etc/tuned/ppd.conf "$REPO/system/etc-tuned/"
cp -r /etc/tuned/vivobook-* "$REPO/system/etc-tuned/" 2>/dev/null || true
[ -f /etc/greetd/config.toml ] && cp /etc/greetd/config.toml "$REPO/system/etc-greetd/"
[ -f /var/lib/noctalia-greeter/greeter.toml ] && sudo cp /var/lib/noctalia-greeter/greeter.toml "$REPO/system/etc-greetd/" && sudo chown "$USER:$USER" "$REPO/system/etc-greetd/greeter.toml"

echo "==> Сохранение обоев и SVG-логотипа..."
cp "$HOME/Pictures/Wallpapers/endfield-4k.png" "$REPO/wallpapers/" 2>/dev/null || true
cp "$HOME/Pictures/Wallpapers/endfield-industries.svg" "$REPO/wallpapers/" 2>/dev/null || true

echo "==> Готово! Все файлы скопированы в $REPO"

# Выгрузка списков установленных пакетов (официальные и AUR)
pacman -Qqen > "$REPO/pkglist-official.txt"
pacman -Qqem > "$REPO/pkglist-aur.txt"
