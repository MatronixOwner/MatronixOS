#!/bin/sh
# remove from airootfs!
# MatronixOS: обрезка при сборке ISO, чтобы готовый ISO был ОДНИМ файлом < 2 ГБ
# (лимит файла в GitHub Releases). Работает только во время pacstrap,
# в установленную систему этот скрипт не выполняется.

# --- Переводы: оставляем только русский и английский ---
for d in /usr/share/locale/*; do
    case "$d" in
        */ru|*/ru_*|*/en|*/en_*|*/C|*/C.*|*/POSIX) ;;
        *) [ -d "$d" ] && rm -rf "$d" ;;
    esac
done
for f in /usr/share/qt6/translations/*.qm; do
    case "$f" in
        *_ru.qm|*/qtbase_ru.qm|*/qtbase_en.qm|*/qt_en.qm) ;;
        *) [ -e "$f" ] && rm -f "$f" ;;
    esac
done

# --- Документация и man/info (игровой/рабочей системе не нужны) ---
rm -rf /usr/share/doc /usr/share/gtk-doc /usr/share/info /usr/share/man 2>/dev/null || true

# --- Прошивки, которые не нужны на x86-ПК с Hyper-V и обычными видеокартами ---
# Оставляем: iwlwifi (файлы в корне firmware), amdgpu, i915, realtek, mediatek, ath*, brcm
for d in \
    /usr/lib/firmware/nvidia \
    /usr/lib/firmware/qlogic \
    /usr/lib/firmware/qcom \
    /usr/lib/firmware/amlogic \
    /usr/lib/firmware/rockchip \
    /usr/lib/firmware/freescale \
    /usr/lib/firmware/mali* \
    /usr/lib/firmware/powervr \
    /usr/lib/firmware/mellanox \
    /usr/lib/firmware/netronome \
    /usr/lib/firmware/liquidio \
    /usr/lib/firmware/cavium \
    /usr/lib/firmware/marvell \
    /usr/lib/firmware/bnx2x \
    /usr/lib/firmware/cxgb4 \
    /usr/lib/firmware/ti-connectivity \
    /usr/lib/firmware/intel \
    /usr/lib/firmware/radeon \
    /usr/lib/firmware/ath9k_htc \
; do
    [ -e "$d" ] && rm -rf "$d"
done

# --- Иконки: убираем большие размеры PNG (128+ и @2x), остаются до 64 и scalable ---
for d in /usr/share/icons/*/[0-9]* /usr/share/icons/*/*/[0-9]* /usr/share/icons/*/*/*/[0-9]* /usr/share/icons/*/*@2x* /usr/share/icons/*/*/*@2x*; do
    case "$d" in
        */128|*/128x128|*/256|*/256x256|*/512|*/512x512|*/1024|*/1024x1024|*@2x*) [ -d "$d" ] && rm -rf "$d" ;;
    esac
done

# --- Обои Plasma: оставляем только MatronixOS ---
for d in /usr/share/wallpapers/*; do
    case "$d" in
        */MatronixOS) ;;
        *) [ -d "$d" ] && rm -rf "$d" ;;
    esac
done

# --- Python: тесты и инструменты разработки не нужны в готовой системе ---
for d in /usr/lib/python3.*/test /usr/lib/python3.*/idlelib /usr/lib/python3.*/ensurepip \
         /usr/lib/python3.*/tkinter/test /usr/lib/python3.*/lib2to3; do
    [ -e "$d" ] && rm -rf "$d"
done

# --- Статические библиотеки (.a) нужны только разработчикам библиотек ---
rm -f /usr/lib/*.a /usr/lib/qt6/*.a 2>/dev/null || true

# --- Poppler: карты шрифтов CJK нужны только для китайских/японских/корейских PDF ---
rm -rf /usr/share/poppler/cMap 2>/dev/null || true

# --- Calamares: переводы установщика только ru/en ---
for f in /usr/share/calamares/translations/*.qm; do
    case "$f" in
        *_ru.qm|*_en.qm) ;;
        *) [ -e "$f" ] && rm -f "$f" ;;
    esac
done

# --- Kate: подсветка синтаксиса только для популярных языков ---
for f in /usr/share/katepart5/syntax/*; do
    case "$f" in
        *python*|*c++*|*cpp*|*bash*|*sh.xml|*html*|*javascript*|*json*|*css*|*markdown*|*xml*|*diff*|*make*|*sql*|*php*|*rust*|*go.xml*|*tex*|*text*|*txt*) ;;
        *) [ -e "$f" ] && rm -f "$f" ;;
    esac
done

# --- Модули ядра staging (экзотические/устаревшие драйверы) ---
for d in /usr/lib/modules/*/kernel/drivers/staging; do
    [ -e "$d" ] && rm -rf "$d"
done

# --- KIO: экзотические протоколы (телефоны/шары) не нужны ---
rm -f /usr/lib/kio-extras/*mtp* /usr/lib/kio-extras/*smb* /usr/lib/kio-extras/*afp* 2>/dev/null || true


# --- Шрифты Noto: оставляем основной Sans (кириллица+латиница) и Mono ---
for f in /usr/share/fonts/noto/*; do
    case "$f" in
        */NotoSans-Regular.ttf|*/NotoSans-Bold.ttf|*/NotoSans-Italic.ttf|*/NotoSans-BoldItalic.ttf|*/NotoSansMono-Regular.ttf|*/NotoSansMono-Bold.ttf|*/NotoSansMono-Italic.ttf|*/NotoSansMono-BoldItalic.ttf|*/NotoSansSymbols-Regular.ttf|*/NotoSansSymbols2-Regular.ttf) ;;
        *) [ -e "$f" ] && rm -f "$f" ;;
    esac
done

# --- Модули ядра: ТВ-тюнеры, FM-радио, промышленные датчики (не нужны) ---
for d in /usr/lib/modules/*/kernel/drivers/media/dvb-* \
         /usr/lib/modules/*/kernel/drivers/media/usb/dvb-usb* \
         /usr/lib/modules/*/kernel/drivers/media/usb/em28xx* \
         /usr/lib/modules/*/kernel/drivers/media/usb/cx231xx* \
         /usr/lib/modules/*/kernel/drivers/media/usb/pvrusb2* \
         /usr/lib/modules/*/kernel/drivers/media/pci \
         /usr/lib/modules/*/kernel/drivers/media/radio \
         /usr/lib/modules/*/kernel/drivers/iio; do
    [ -e "$d" ] && rm -rf "$d"
done

exit 0
