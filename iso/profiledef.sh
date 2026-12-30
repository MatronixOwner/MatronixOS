#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="matronixos"
iso_label="MATRONIXOS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="MatronixOwner <https://github.com/MatronixOwner>"
iso_application="MatronixOS Live/Install DVD"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="arch"
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
# xz плотнее zstd на уже сжатых бинарниках: так ISO влезает в ОДИН файл < 2 ГБ
# (лимит GitHub Releases). Распаковка при установке чуть медленнее, зато один файл.
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
kernel_params_aarch64="clk_ignore_unused pd_ignore_unused arm64.nopauth"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/sudoers.d/matronix-live"]="0:0:440"
  ["/usr/local/lib/matronix-prune.sh"]="0:0:755"
  ["/root"]="0:0:750"
  ["/root/.automated_script.sh"]="0:0:755"
  ["/root/.gnupg"]="0:0:700"
  ["/usr/local/bin/choose-mirror"]="0:0:755"
  ["/usr/local/bin/Installation_guide"]="0:0:755"
  ["/usr/local/bin/livecd-sound"]="0:0:755"
  ["/usr/local/bin/matronix-setup"]="0:0:755"
  ["/usr/local/bin/matronix-browser"]="0:0:755"
  ["/usr/local/bin/matronix-launcher"]="0:0:755"
  ["/home/matronix"]="1000:1000:755"
  ["/home/matronix/Desktop"]="1000:1000:755"
  ["/home/matronix/.config"]="1000:1000:755"
  ["/home/matronix/.config/autostart"]="1000:1000:755"
  ["/home/matronix/Desktop/matronix-installer.desktop"]="1000:1000:755"
  ["/home/matronix/.config/autostart/matronix-installer.desktop"]="1000:1000:644"
  ["/opt/matronix"]="0:0:755"
  ["/opt/matronix/launcher/matronix-launcher"]="0:0:755"
)
