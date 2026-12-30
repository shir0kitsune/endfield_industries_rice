#!/bin/bash
set -e

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

echo "==> [1/6] Проверка и установка пакетов..."
sudo pacman -Syu --needed --noconfirm git base-devel

if ! command -v yay &> /dev/null; then
    echo "==> Установка AUR-хелпера yay..."
    git clone https://archlinux.org /tmp/yay-bin
    (cd /tmp/yay-bin && makepkg -si --noconfirm)
    rm -rf /tmp/yay-bin
fi

if [ -f "$REPO/pkglist-official.txt" ]; then
    echo "==> Установка официальных пакетов из pkglist-official.txt..."
    sudo pacman -S --needed --noconfirm - < "$REPO/pkglist-official.txt"
fi

if [ -f "$REPO/pkglist-aur.txt" ]; then
    echo "==> Установка AUR-пакетов из pkglist-aur.txt..."
    yay -S --needed --noconfirm - < "$REPO/pkglist-aur.txt"
fi

echo "==> [2/6] Резервное копирование старых конфигов в $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR" "$HOME/.config" "$HOME/.local/bin" "$HOME/Pictures/Wallpapers"

for item in "$REPO/config/"*; do
    base=$(basename "$item")
    if [ -e "$HOME/.config/$base" ]; then
        mv "$HOME/.config/$base" "$BACKUP_DIR/"
    fi
    cp -r "$item" "$HOME/.config/"
done

[ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$BACKUP_DIR/.zshrc"
[ -f "$REPO/zshrc" ] && cp "$REPO/zshrc" "$HOME/.zshrc"

echo "==> [3/6] Установка скриптов и обоев..."
if [ -d "$REPO/local-bin" ]; then
    cp -r "$REPO/local-bin/"* "$HOME/.local/bin/" 2>/dev/null || true
    chmod +x "$HOME/.local/bin/"* 2>/dev/null || true
fi

if [ -d "$REPO/nautilus-scripts" ]; then
    mkdir -p "$HOME/.local/share/nautilus/scripts"
    cp -r "$REPO/nautilus-scripts/"* "$HOME/.local/share/nautilus/scripts/" 2>/dev/null || true
    chmod +x "$HOME/.local/share/nautilus/scripts/"* 2>/dev/null || true
fi

if [ -d "$REPO/wallpapers" ]; then
    cp -r "$REPO/wallpapers/"* "$HOME/Pictures/Wallpapers/" 2>/dev/null || true
fi

echo "==> [4/6] Адаптация путей и тем GTK/Qt..."
# Подмена путей пользователя в конфигах Qt и Noctalia
find "$HOME/.config/qt6ct" "$HOME/.config/qt5ct" "$HOME/.config/noctalia" -type f 2>/dev/null | while read -r file; do
    sed -i "s|/home/[^/]*/|$HOME/|g" "$file" 2>/dev/null || true
done

# Перенос темы иконок Papirus-Dark в каталог пользователя для работы с Noctalia
if [ -d "/usr/share/icons/Papirus-Dark" ]; then
    mkdir -p "$HOME/.local/share/icons"
    cp -rn /usr/share/icons/Papirus /usr/share/icons/Papirus-Dark "$HOME/.local/share/icons/" 2>/dev/null || true
    command -v papirus-folders &> /dev/null && papirus-folders -C grey --theme Papirus-Dark -u || true
fi

# Применение настроек GTK и шрифтов
if command -v gsettings &> /dev/null; then
    gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' || true
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
    gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' || true
    gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic' || true
    gsettings set org.gnome.desktop.interface cursor-size 24 || true
    gsettings set org.gnome.desktop.interface font-name 'IBM Plex Sans 10' || true
    gsettings set org.gnome.desktop.interface monospace-font-name 'Iosevka Nerd Font 11' || true
fi

echo "==> [5/6] Обновление кэша шрифтов и иконок..."
fc-cache -fv > /dev/null
[ -d "$HOME/.local/share/icons/Papirus-Dark" ] && gtk-update-icon-cache -f "$HOME/.local/share/icons/Papirus-Dark" >/dev/null 2>&1 || true

echo "==> [6/6] Настройка оболочки Zsh по умолчанию..."
if [ "$SHELL" != "/usr/bin/zsh" ] && [ -x "/usr/bin/zsh" ]; then
    chsh -s /usr/bin/zsh
fi

echo "=========================================================="
echo "Готово! Райс Endfield успешно развёрнут."
echo "Старые конфиги сохранены в: $BACKUP_DIR"
echo "Перезагрузите систему или войдите в сессию Niri."
echo "=========================================================="
