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
# Оставляем: intel (iwlwifi), amdgpu, radeon, i915, realtek, mediatek, ath*, brcm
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
    /usr/lib/firmware/intel/ice \
; do
    [ -e "$d" ] && rm -rf "$d"
done

exit 0
