#!/usr/bin/env bash
# build.sh — локальная сборка ISO MatronixOS через Docker.
# Требования: Docker, ~20 ГБ свободного места, интернет.
# Результат: out/matronixos-*.iso
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="${MATRONIX_WORK:-$ROOT/.tmp/build}"

echo "==> Сборка MatronixOS (archiso в Docker)"
mkdir -p "$WORK" "$ROOT/out"

docker run --rm --privileged \
    -v "$ROOT:/workspace" \
    -w /workspace \
    -e SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-}" \
    archlinux:latest \
    bash -c '
        set -euo pipefail
        pacman-key --init
        pacman -Sy --noconfirm --needed archlinux-keyring
        pacman -S --noconfirm --needed archiso git curl python file
        ./scripts/fetch-assets.sh
        mkarchiso -v -w /workspace/.tmp/build/work -o /workspace/out /workspace/iso
    '

echo "==> Готово:"
ls -lh "$ROOT/out"
