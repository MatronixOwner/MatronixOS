# Сборка MatronixOS

ISO собирается инструментом [archiso](https://gitlab.archlinux.org/archlinux/archiso) поверх профиля Arch Linux (releng) с пакетами и конфигами MatronixOS.

## Вариант 1: GitHub Actions (рекомендуется)

1. Открой репозиторий → вкладка **Actions** → **Build ISO** → **Run workflow**.
2. Либо просто запушь изменения в `main` (сборка запустится сама), либо поставь тег:

```bash
git tag v0.1.0 && git push origin v0.1.0
```

3. Через 30–60 минут ISO появится в **Releases** (тег `nightly` для ветки main, твой тег — для версии) и в артефактах прогона (хранятся 14 дней).

Что делает workflow (`.github/workflows/build-iso.yml`):

- чистит место на runner'е, поднимает loop-устройства;
- запускает `mkarchiso` в привилегированном контейнере `archlinux`;
- внутри контейнера `scripts/fetch-assets.sh` скачивает тему WhiteSur, браузер Matronix (venv + PySide6) и MatronixPrismLauncher в корень будущей системы;
- проверяет ISO (El Torito, initramfs, EFI-загрузчик), считает SHA-256;
- если ISO больше 1900 МБ — режет на части (лимит GitHub Releases — 2 ГБ на файл);
- публикует/обновляет релиз.

## Вариант 2: локально

Нужен Docker и ~20 ГБ места:

```bash
./build.sh
# результат: out/matronixos-YYYY.MM.DD-x86_64.iso
```

Проверка в виртуалке (если установлены qemu и ovmf):

```bash
qemu-system-x86_64 -m 1024 -enable-kvm -cdrom out/matronixos-*.iso -boot d
```

## Устройство профиля `iso/`

| Файл | Что делает |
| --- | --- |
| `profiledef.sh` | имя ISO, сжатие zstd, права на файлы |
| `packages.x86_64` | пакеты: Plasma, Calamares, драйверы Vulkan, приложения Matronix-окружения |
| `pacman.conf` | репозитории (включая multilib для Steam/32-бит) |
| `airootfs/` | корень живой системы: автологин `matronix`, zram, тёмная тема, Calamares, обои |
| `airootfs/etc/calamares/` | установщик: разделы, пользователи, GRUB |
| `airootfs/etc/skel/` | настройки первого входа: WhiteSur-dark, kvantum, без Baloo |

## Скрипты

- `scripts/fetch-assets.sh` — запускается перед mkarchiso: темы, браузер (venv), лаунчер;
- `tools/reassemble-iso.sh` — собирает цельный ISO из `*.part-*` и проверяет SHA-256;
- `matronix-setup` — уже внутри системы: `steam`, `games`, `update`, `info`.

## Отладка

- Лог mkarchiso подробный (`-v`); упавший шаг виден сразу в Actions.
- Права на бинарники восстанавливает pacman-хук `airootfs/etc/pacman.d/hooks/50-matronix-perms.hook`.
- Локали генерирует хук `10-matronix-locale-gen.hook` (ru_RU + en_US).
