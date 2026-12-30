# MatronixOS

**Лёгкая тёмная игровая система в стиле macOS.** KDE Plasma, работает даже на ПК с 1 ГБ оперативной памяти, оформление «Liquid Glass» — тёмно-серое, как в новых macOS. Сразу с твоими программами: браузер **Matronix** и лаунчер **MatronixPrismLauncher**.

[![Build ISO](https://github.com/MatronixOwner/MatronixOS/actions/workflows/build-iso.yml/badge.svg)](https://github.com/MatronixOwner/MatronixOS/actions/workflows/build-iso.yml)
[![Скачать ISO](https://img.shields.io/badge/⬇_Скачать_ISO-2ea44f?logo=github)](https://github.com/MatronixOwner/MatronixOS/releases/latest)

## Скачать

👉 **<https://github.com/MatronixOwner/MatronixOS/releases/latest>**

- Релиз содержит **один файл `*.iso`** — скачивается и монтируется сразу, собирать ничего не нужно.
- Файлы `*.part-*` остались только как аварийный запасной вариант: если ISO вдруг не влез в лимит GitHub (2 ГБ), скачай **все части в одну папку** и запусти `./reassemble-iso.sh <имя.iso>` (скрипт лежит рядом).

Запись на флешку: **balenaEtcher**, **Rufus** (режим DD) или `dd if=matronixos-*.iso of=/dev/sdX bs=4M status=progress`.

## Характеристики

| | |
| --- | --- |
| 🎨 **Стиль** | Тёмно-серый «Liquid Glass»: тема WhiteSur, док внизу, меню-бар сверху, обои из матового стекла |
| 🪶 **Лёгкость** | zram вместо свопа, выключенные индексация Baloo и тяжёлые эффекты, без ненужных сервисов — **хватает 1 ГБ ОЗУ** |
| 🎮 **Игры** | Vulkan (AMD/Intel), Mesa, GameMode, MangoHud, MatronixPrismLauncher (Minecraft + Modrinth) уже внутри; Steam — одной командой |
| 📦 **Готово к работе** | Браузер Matronix (интернет, PDF и картинки), Konsole, Dolphin, Kate, Spectacle |
| 🔧 **Установка** | Calamares: несколько кликов, dual-boot с Windows, ext4/btrfs/xfs |
| 🌐 **Лёгкая в освоении** | Всё как на маке: клик один — открытие, док с приложениями, меню «Пуск» слева сверху |

## Системные требования

- **Минимум:** 1 ГБ ОЗУ, 2 ядра, 15 ГБ диска, видеокарта с поддержкой Vulkan или OpenGL
- **Комфортно:** 2+ ГБ ОЗУ, SSD

## Быстрый старт (live-режим)

1. Записать ISO на флешку и загрузиться с неё.
2. Войти в систему: пользователь `matronix`, пароль `matronix` (автологин).
3. Установщик запустится сам — или ярлык **«Установка MatronixOS»** на рабочем столе.
4. После установки — вход под своим именем.

## Hyper-V

В Hyper-V система ставится так же, есть 3 важных момента: **Generation 2**,
**Secure Boot выключен** (иначе чёрный экран), памяти на live+установку — **4 ГБ**
статической. Полная таблица настроек, PowerShell-скрипт создания ВМ в один клик
(`scripts/create-hyperv-vm.ps1`) и разбор проблем — в [docs/HYPERV.md](docs/HYPERV.md).
В ISO уже включены гостевые службы Hyper-V (`hyperv`: KVP/VSS) — IP гостя виден
прямо в Hyper-V Manager.

## Что предустановлено

- **Matronix** (`matronix-browser`) — твой браузер, собран из [Matronix_Browser](https://github.com/MatronixOwner/Matronix_Browser)
- **MatronixPrismLauncher** (`matronix-launcher`) — твой лаунчер Minecraft из [MatronixLauncher](https://github.com/MatronixOwner/MatronixLauncher)
- **matronix-setup** — помощник в терминале:

```bash
matronix-setup games    # что с играми и как достать остальное
sudo matronix-setup steam   # поставить Steam (одной командой)
sudo matronix-setup update  # обновить систему
matronix-setup info     # о системе и памяти
```

## Сборка самому

Локально (нужен Docker):

```bash
git clone https://github.com/MatronixOwner/MatronixOS.git
cd MatronixOS
./build.sh            # результат в out/
```

Или дать сборку GitHub: вкладка **Actions → Build ISO → Run**. Готовый ISO появится в [релизах](https://github.com/MatronixOwner/MatronixOS/releases) (тег `nightly`) и в артефактах прогона. Подробности — в [docs/BUILD.md](docs/BUILD.md).

## Структура

```
iso/                 профиль archiso: пакеты, конфиги живой системы, Calamares
scripts/             fetch-assets.sh — темы WhiteSur + браузер + лаунчер в ISO
branding/            логотип и обои Liquid Glass
tools/               reassemble-iso.sh — сборка ISO из частей
.github/workflows/   сборка ISO в CI и публикация релиза
docs/                документация
```

## Лицензия

GPL-3.0-or-later. Оформление WhiteSur — GPL-3.0 (vinceliuice). Программы Matronix — по лицензиям своих репозиториев.
