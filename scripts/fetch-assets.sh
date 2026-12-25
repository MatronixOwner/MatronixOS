#!/usr/bin/env bash
# fetch-assets.sh — скачивает темы оформления и приложения Matronix в iso/airootfs.
# Запускается ДО mkarchiso, на сборочной машине с доступом в интернет
# (в CI — внутри привилегированного контейнера Arch Linux).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AIROOTFS="$ROOT/iso/airootfs"
CACHE="$ROOT/.tmp/assets"
mkdir -p "$CACHE" "$AIROOTFS/opt/matronix"

log() { printf '\n=== %s\n' "$*"; }

# ---------------------------------------------------------------- helpers
need_cmd() { command -v "$1" >/dev/null 2>&1 || { echo "ОШИБКА: нет команды $1"; exit 1; }; }
need_cmd git; need_cmd curl; need_cmd python3

# ------------------------------------------------- 1. Оформление WhiteSur
# Тёмно-серый «Liquid Glass»: панели, иконки, окна, цвета, Kvantum.
if [ ! -d "$CACHE/WhiteSur-kde/.git" ]; then
    log "Клонируем тему WhiteSur-kde"
    git clone --depth 1 https://github.com/vinceliuice/WhiteSur-kde "$CACHE/WhiteSur-kde"
fi
SRC="$CACHE/WhiteSur-kde"

log "Ставим темы Plasma / aurorae / цвета / Kvantum"
mkdir -p "$AIROOTFS/usr/share/plasma/desktoptheme" \
         "$AIROOTFS/usr/share/plasma/look-and-feel" \
         "$AIROOTFS/usr/share/aurorae/themes" \
         "$AIROOTFS/usr/share/color-schemes" \
         "$AIROOTFS/usr/share/Kvantum"

for variant in "" "-dark"; do
    rm -rf "$AIROOTFS/usr/share/plasma/desktoptheme/WhiteSur${variant}"
    cp -r "$SRC/plasma/desktoptheme/WhiteSur${variant}" "$AIROOTFS/usr/share/plasma/desktoptheme/"
    cp -r "$SRC/plasma/desktoptheme/icons"  "$AIROOTFS/usr/share/plasma/desktoptheme/WhiteSur${variant}/" 2>/dev/null || true
    cp -r "$SRC/plasma/desktoptheme/weather" "$AIROOTFS/usr/share/plasma/desktoptheme/WhiteSur${variant}/" 2>/dev/null || true

    rm -rf "$AIROOTFS/usr/share/plasma/look-and-feel/com.github.vinceliuice.WhiteSur${variant}"
    cp -r "$SRC/plasma/look-and-feel/com.github.vinceliuice.WhiteSur${variant}" \
          "$AIROOTFS/usr/share/plasma/look-and-feel/"
done

cp -r "$SRC/color-schemes/." "$AIROOTFS/usr/share/color-schemes/"
cp -r "$SRC/Kvantum/WhiteSur"       "$AIROOTFS/usr/share/Kvantum/" 2>/dev/null || true
cp -r "$SRC/Kvantum/WhiteSur-dark"  "$AIROOTFS/usr/share/Kvantum/" 2>/dev/null || true

# Оконные декорации (кнопки окна как в macOS)
stage_aurorae() {
    local color="$1" name dest
    name="WhiteSur${color}"
    dest="$AIROOTFS/usr/share/aurorae/themes/$name"
    rm -rf "$dest"; mkdir -p "$dest"
    cp -r "$SRC/aurorae/main/$name/."  "$dest/"
    cp -r "$SRC/aurorae/common/assets${color}/." "$dest/"
    cp "$SRC/aurorae/metadata.desktop" "$SRC/aurorae/metadata.json" "$dest/"
    cp "$SRC/aurorae/main/${name}rc" "$dest/${name}rc"
    sed -i "s/WhiteSur/$name/g" "$dest/metadata.desktop" "$dest/metadata.json"
}
stage_aurorae ""
stage_aurorae "-dark"

# ------------------------------------- 2. Раскладка «меню сверху + док»
# Дописываем в раскладку WhiteSur установку наших тёмных серых обоев.
WALLPAPER='/usr/share/wallpapers/MatronixOS/contents/images/1920x1080.jpg'
WALLPAPER_JS=$(cat <<EOF
// MatronixOS: тёмные серые обои Liquid Glass
try {
    var __wpList = (typeof desktopsForScreen === 'function')
        ? desktopsForScreen(panelScreen) : desktops();
    for (var __i = 0; __i < __wpList.length; __i++) {
        var __d = __wpList[__i];
        __d.wallpaperPlugin = "org.kde.image";
        __d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
        __d.writeConfig("Image", "$WALLPAPER");
    }
} catch (e) {}
EOF
)

for variant in "" "-dark"; do
    lf="$AIROOTFS/usr/share/plasma/look-and-feel/com.github.vinceliuice.WhiteSur${variant}/contents/layouts/org.kde.plasma.desktop-layout.js"
    if [ -f "$lf" ]; then
        printf '\n%s\n' "$WALLPAPER_JS" >> "$lf"
    fi
done

# Та же раскладка в skel — стартует даже без применения Global Theme
mkdir -p "$AIROOTFS/etc/skel/.config"
LAYOUT_SRC="$AIROOTFS/usr/share/plasma/look-and-feel/com.github.vinceliuice.WhiteSur-dark/contents/layouts/org.kde.plasma.desktop-layout.js"
if [ -f "$LAYOUT_SRC" ]; then
    cp "$LAYOUT_SRC" "$AIROOTFS/etc/skel/.config/plasma-org.kde.plasma.desktop-layout.js"
fi

# ------------------------------------------------- 2b. Иконки и курсоры
if [ ! -d "$CACHE/WhiteSur-icon-theme/.git" ]; then
    log "Клонируем WhiteSur-icon-theme"
    git clone --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme "$CACHE/WhiteSur-icon-theme"
fi
rm -rf "$AIROOTFS/usr/share/icons/WhiteSur"
mkdir -p "$AIROOTFS/usr/share/icons"
cp -r "$CACHE/WhiteSur-icon-theme/src" "$AIROOTFS/usr/share/icons/WhiteSur"

if [ ! -d "$CACHE/WhiteSur-cursors/.git" ]; then
    log "Клонируем WhiteSur-cursors"
    git clone --depth 1 https://github.com/vinceliuice/WhiteSur-cursors "$CACHE/WhiteSur-cursors"
fi
rm -rf "$AIROOTFS/usr/share/icons/WhiteSur-cursors"
cp -r "$CACHE/WhiteSur-cursors/dist" "$AIROOTFS/usr/share/icons/WhiteSur-cursors"

# ------------------------------------------------ 3. Matronix (браузер)
if [ ! -d "$CACHE/Matronix_Browser/.git" ]; then
    log "Клонируем Matronix_Browser"
    git clone --depth 1 https://github.com/MatronixOwner/Matronix_Browser "$CACHE/Matronix_Browser"
fi
log "Собираем окружение браузера (PySide6 + QtWebEngine)"
rm -rf "$AIROOTFS/opt/matronix/browser"
mkdir -p "$AIROOTFS/opt/matronix"
cp -r "$CACHE/Matronix_Browser" "$AIROOTFS/opt/matronix/browser"
rm -rf "$AIROOTFS/opt/matronix/browser/.git"
python3 -m venv "$AIROOTFS/opt/matronix/browser/venv"
"$AIROOTFS/opt/matronix/browser/venv/bin/pip" install --no-cache-dir --disable-pip-version-check -q --upgrade pip
"$AIROOTFS/opt/matronix/browser/venv/bin/pip" install --no-cache-dir --disable-pip-version-check \
    -r "$AIROOTFS/opt/matronix/browser/requirements.txt"
chmod +x "$AIROOTFS/opt/matronix/browser/venv/bin/"* || true

# ------------------------------------ 4. MatronixPrismLauncher (Minecraft)
LAUNCHER_URL="https://github.com/MatronixOwner/MatronixLauncher/releases/download/v0.1.0-alpha.12/MatronixPrismLauncher-Linux-portable.tar.gz"
if [ ! -f "$CACHE/launcher.tar.gz" ]; then
    log "Качаем MatronixPrismLauncher"
    curl -fsSL -o "$CACHE/launcher.tar.gz" "$LAUNCHER_URL"
fi
log "Распаковываем лаунчер"
rm -rf "$CACHE/launcher-extract"
mkdir -p "$CACHE/launcher-extract"
tar xzf "$CACHE/launcher.tar.gz" -C "$CACHE/launcher-extract"
rm -rf "$AIROOTFS/opt/matronix/launcher"
mkdir -p "$AIROOTFS/opt/matronix/launcher"

img="$(find "$CACHE/launcher-extract" -maxdepth 4 -name '*.AppImage' | head -n1 || true)"
if [ -n "$img" ]; then
    cp "$img" "$AIROOTFS/opt/matronix/launcher/matronix-launcher"
else
    # Portable-архив: копируем дерево целиком и ищем главный бинарник
    cp -r "$CACHE/launcher-extract/." "$AIROOTFS/opt/matronix/launcher/"
    mainexe="$(find "$AIROOTFS/opt/matronix/launcher" -maxdepth 3 -type f -perm -u+x \
               \( -iname '*matronix*' -o -iname '*prism*' -o -iname '*launcher*' \) \
               ! -name '*.so*' ! -name '*.py' | head -n1 || true)"
    if [ -n "$mainexe" ] && [ "$(basename "$mainexe")" != "matronix-launcher" ]; then
        ln -sf "$mainexe" "$AIROOTFS/opt/matronix/launcher/matronix-launcher"
    fi
fi
chmod +x "$AIROOTFS/opt/matronix/launcher/matronix-launcher" 2>/dev/null || true
find "$AIROOTFS/opt/matronix/launcher" -maxdepth 1 -type f -name '*.sh' -exec chmod +x {} + 2>/dev/null || true

# Иконка лаунчера (если есть в архиве)
icon="$(find "$CACHE/launcher-extract" -maxdepth 4 -type f -name '*.png' \
        | grep -iE 'icon|logo|prism' | head -n1 || true)"
if [ -n "$icon" ]; then
    cp "$icon" "$AIROOTFS/usr/share/pixmaps/matronix-launcher.png"
fi

# ----------------------------------------------- 5. Права на все бинарники
chmod +x "$AIROOTFS/usr/local/bin/"* 2>/dev/null || true
chmod +x "$AIROOTFS/home/matronix/Desktop/"*.desktop 2>/dev/null || true

log "Готово: темы, браузер и лаунчер размещены в airootfs"
du -sh "$AIROOTFS/opt/matronix" || true
