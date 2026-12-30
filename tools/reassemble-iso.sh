#!/usr/bin/env bash
# reassemble-iso.sh — собрать цельный ISO из частей *.part-*.
# Использование: ./reassemble-iso.sh matronixos-YYYY.MM.DD-x86_64.iso
set -euo pipefail

iso="${1:?Использование: ./reassemble-iso.sh <имя.iso>}"

if compgen -G "${iso}.part-*" > /dev/null; then
    # shellcheck disable=SC2012
    cat $(ls -1 "${iso}".part-* | sort) > "$iso"
    echo "Собран $iso"
else
    echo "Части ${iso}.part-* не найдены — возможно, ISO цельный." >&2
    exit 1
fi

if [ -f "${iso}.sha256" ]; then
    sha256sum -c "${iso}.sha256"
fi
echo "OK. Записывай: balenaEtcher / Rufus / dd if=$iso of=/dev/sdX bs=4M status=progress"
