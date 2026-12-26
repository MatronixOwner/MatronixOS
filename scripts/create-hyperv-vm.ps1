<#
.SYNOPSIS
    Создаёт виртуальную машину Hyper-V для MatronixOS с правильными настройками:
    Generation 2 (UEFI), Secure Boot ВЫКЛ, статическая память, DVD с ISO первым
    в порядке загрузки.

.DESCRIPTION
    Запускать в PowerShell ОТ ИМЕНИ АДМИНИСТРАТОРА на хосте с включённым Hyper-V.

.EXAMPLE
    .\create-hyperv-vm.ps1 -IsoPath "C:\Downloads\matronixos-2026.12.26-x86_64.iso"

.EXAMPLE
    .\create-hyperv-vm.ps1 -IsoPath "D:\iso\matronixos.iso" -MemoryMB 8192 -CpuCount 4 -DiskGB 64
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$IsoPath,

    [string]$VmName   = "MatronixOS",
    [int]$MemoryMB    = 4096,
    [int]$CpuCount    = 4,
    [int]$DiskGB      = 64,
    [string]$VhdPath  = ""
)

$ErrorActionPreference = "Stop"

# --- проверки ---
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Запусти PowerShell ОТ ИМЕНИ АДМИНИСТРАТОРА (правый клик -> Run as administrator)."
}
if (-not (Get-Module -ListAvailable -Name Hyper-V)) {
    throw "Модуль Hyper-V не найден. Включи роль Hyper-V: Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All"
}
if (-not (Test-Path $IsoPath)) {
    throw "ISO не найден по пути: $IsoPath"
}
if (Get-VM -Name $VmName -ErrorAction SilentlyContinue) {
    throw "ВМ с именем '$VmName' уже существует. Выбери другое имя: -VmName ..."
}
if (-not $VhdPath) {
    $VhdPath = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "Hyper-V\Virtual Hard Disks\$VmName.vhdx"
}

# --- создать ВМ: поколение 2, виртуальный диск, сеть Default Switch ---
$vm = New-VM -Name $VmName -Generation 2 -MemoryStartupBytes ($MemoryMB * 1MB) `
    -NewVHDPath $VhdPath -NewVHDSizeBytes ($DiskGB * 1GB) `
    -SwitchName "Default Switch"
Write-Host "ВМ создана: $VmName"
Write-Host "  VHDX: $VhdPath ($DiskGB ГБ, динамический)"

# --- процессор и СТАТИЧЕСКАЯ память (динамическая мешает live-установке) ---
Set-VMProcessor -VMName $VmName -Count $CpuCount
Set-VMMemory -VMName $VmName -DynamicMemoryEnabled $false -StartupBytes ($MemoryMB * 1MB)

# --- Secure Boot ВЫКЛ (загрузчик MatronixOS не подписан ключом Microsoft) ---
Set-VMFirmware -VMName $VmName -EnableSecureBoot Off

# --- DVD с ISO и он же первым в порядке загрузки ---
$dvd = Add-VMDvdDrive -VMName $VmName -Path (Resolve-Path $IsoPath).Path -PassThru
$hdd = Get-VMHardDiskDrive -VMName $VmName
try {
    Set-VMFirmware -VMName $VmName -BootOrder @($dvd, $hdd, (Get-VMNetworkAdapter -VMName $VmName))
    Write-Host "Порядок загрузки: DVD (ISO) -> диск -> сеть"
} catch {
    Write-Host "Не удалось задать порядок загрузки автоматически ($($_.Exception.Message))"
    Write-Host "СДЕЛАЙ ВРУЧНУЮ: Hyper-V Manager -> $VmName -> Settings -> Firmware -> DVD Drive первым."
}

# --- автоматические контрольные точки не нужны ---
try { Set-VM -VMName $VmName -AutomaticCheckpointsEnabled $false } catch { }

Write-Host ""
Write-Host "ГОТОВО. Дальше в Hyper-V Manager:"
Write-Host "  1) Connect -> кнопка Start"
Write-Host "  2) Дождаться загрузки live-системы (автологин matronix/matronix)"
Write-Host "  3) Установщик Calamares запустится сам"
Write-Host "  4) После установки: выключить ВМ, убрать ISO из DVD (Settings -> DVD Drive -> None),"
Write-Host "     в Firmware поставить Hard Drive первым."
