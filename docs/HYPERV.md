# MatronixOS в Hyper-V — настройки виртуальной машины

Полностью готовая инструкция: скачал ISO → создал ВМ с параметрами ниже →
включился live-режим (автологин уже включён) → поставил систему Calamares.

## Скачать ISO

Последняя сборка: <https://github.com/MatronixOwner/MatronixOS/releases/latest>

- В релизе **один файл `*.iso`** — он готов сразу, монтируй его в DVD-привод ВМ.
- Если вдруг лежат файлы `*.part-000`, `*.part-001` (запасной вариант сборки) —
  скачай **все части в одну папку** с файлом `reassemble-iso.sh` и запусти:

```bash
./reassemble-iso.sh matronixos-2026.12.26-x86_64.iso
```

Проверка целостности — рядом лежит `*.iso.sha256`:

```powershell
Get-FileHash .\matronixos-*.iso -Algorithm SHA256
```

## Параметры ВМ (Hyper-V Manager)

| Параметр | Значение | Почему |
| --- | --- | --- |
| **Поколение** (Generation) | **2** | UEFI + systemd-boot/GRUB из ISO; быстрая загрузка |
| **Secure Boot** | **ВЫКЛ** (Settings → Security → Enable Secure Boot — снять галочку) | ⚠️ Критично: загрузчик MatronixOS не подписан ключом Microsoft — с включённым Secure Boot будет чёрный экран / «Authentication violation» |
| **ОЗУ** | **4096 МБ** (комфортно), минимум 2048 МБ для live+установки | KDE Plasma live-сессия + Calamares; на 1 ГБ из «минимальных требований» заработает только уже установленная система |
| **Динамическая память** | **ВЫКЛ** (статическая) на время установки | Live-среда не любит, когда Hyper-V отбирает память; после установки можно вернуть |
| **Процессоры** | **4** vCPU (минимум 2) | Plasma + установка идут заметно бодрее |
| **Диск** | VHDX, динамически расширяемый, **64 ГБ** (минимум 32 ГБ) | На установленную систему с играми 15 ГБ из минимума быстро закончится |
| **Сеть** | **Default Switch** (NAT, есть интернет и DHCP) | Для установки интернета не нужно, но для обновлений — да. Внешний свитч нужен, только если хочешь IP в локальной сети |
| **DVD** | Подключить скачанный `.iso` | Порядок загрузки: **DVD первым** (Settings → Firmware → Boot order) |
| **Контрольные точки** | автоматические — ВЫКЛ (по желанию) | Не захламляют диск снапшотами |

Что **не** нужно трогать: TPM для Gen2 по умолчанию выключен — и не включай
(без Secure Boot он не требуется), Enhanced Session Mode для Linux не работает —
оставь обычное подключение, Replication — выкл.

## Быстрый способ — PowerShell (от имени администратора)

В репозитории лежит готовый скрипт `scripts/create-hyperv-vm.ps1` — он создаёт
ВМ со всеми параметрами выше одной командой:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\create-hyperv-vm.ps1 `
  -IsoPath "C:\Downloads\matronixos-2026.12.26-x86_64.iso"
```

Параметры по желанию: `-MemoryMB 4096 -CpuCount 4 -DiskGB 64 -VmName MatronixOS`.
После запуска останется только нажать **Connect → Start** в Hyper-V Manager
(скрипт сам ставит DVD первым в boot order и выключает Secure Boot).

## Запуск и установка

1. Start ВМ → меню загрузки MatronixOS (15 секунд) → live-система, автологин
   `matronix` / `matronix`, пароль нигде не спрашивает при входе. Сеть поднимается
   сама (NetworkManager), интернет — через Default Switch.
2. Установщик Calamares запустится сам (или ярлык **«Установка MatronixOS»**
   на рабочем столе). Разметка: можно «по всему диску» (ext4 — самый простой
   вариант) или вручную; dual-boot с Windows на том же VHDX не предполагается —
   ВМ отдельная.
3. После установки: выключить ВМ → **Settings → DVD Drive → None** (убрать ISO)
   → Firmware: первым поставить **Hard Drive** → Start. Вход — под пользователем,
   которого создал Calamares.

В установленной системе уже включены службы Hyper-V (`hv_kvp_daemon` — в Hyper-V
Manager у ВМ виден IP-адрес гостя, `hv_vss_daemon` — корректные checkpoint'ы),
`qemu-guest-agent`, VMware/VirtualBox guest tools — ISO одна и та же для всех
гипервизоров.

## Если что-то не так

| Симптом | Лечение |
| --- | --- |
| Чёрный экран сразу после Start, логотипа нет | Secure Boot включён → выключи (Settings → Security). И проверь Generation 2 |
| В меню загрузки выбрал пункт, а дальше чёрный экран/мигает курсор | ОЗУ мало или динамическая память отобрала → 4096 МБ статической |
| Загрузилась Windows-установка / «Boot failure» | DVD не первый в Firmware Boot Order, или ISO не смонтирован — Settings → Firmware: DVD первым; Settings → DVD Drive: путь к ISO |
| Нет интернета в live | Адаптер должен быть **Default Switch**; проверить IP: `ip a` в Konsole. Перезапуск NetworkManager: `sudo systemctl restart NetworkManager` |
| Установщик не запустился сам | Ярлык на рабочем столе или в терминале: `calamares` (от sudo не надо — сам попросит пароль `matronix`) |
| Маленькое разрешение экрана | В Gen2 без Enhanced Session Mode разрешение задаётся в самой гостевой системе: Параметры Plasma → Экран. Для Hyper-V этого достаточно (драйвер `hyperv_fb` в ядре) |
| После установки снова грузится ISO и предлагает установку | Не убрал ISO из DVD или не поменял boot order на Hard Drive первым |
