##
## Boot
##

_main() {
  _data_uuid="$(blkid -s UUID -o value "/dev/${DATA_PARTITION}")"

  _log 'Setting boot...'

  (set -ex
    arch-chroot /mnt bootctl --esp-path=/efi --boot-path=/boot install

    arch-chroot /mnt tee /boot/loader/loader.conf \
      < $(dirname "$0")/../src/assets/boot/loader/loader.conf

    sed \
      -e "s/{{ data_uuid }}/${_data_uuid}/g" \
      $(dirname "$0")/../src/assets/boot/loader/entries/arch-linux.conf.tpl \
      | arch-chroot /mnt tee /boot/loader/entries/arch-linux.conf

    sed \
      -e "s/{{ data_uuid }}/${_data_uuid}/g" \
      $(dirname "$0")/../src/assets/boot/loader/entries/arch-linux-fallback.conf.tpl \
      | arch-chroot /mnt tee /boot/loader/entries/arch-linux-fallback.conf

    sed \
      -e "s/{{ data_uuid }}/${_data_uuid}/g" \
      $(dirname "$0")/../src/assets/boot/loader/entries/arch-linux-zen.conf.tpl \
      | arch-chroot /mnt tee /boot/loader/entries/arch-linux-zen.conf

    sed \
      -e "s/{{ data_uuid }}/${_data_uuid}/g" \
      $(dirname "$0")/../src/assets/boot/loader/entries/arch-linux-zen-fallback.conf.tpl \
      | arch-chroot /mnt tee /boot/loader/entries/arch-linux-zen-fallback.conf

    arch-chroot /mnt setterm -cursor on >> /etc/issue

    arch-chroot /mnt tee /etc/sysctl.d/20-quiet.conf \
      < $(dirname "$0")/../src/assets/etc/sysctl.d/20-quiet.conf

    mkdir -p /mnt/etc/systemd/system/getty@tty7.service.d

    arch-chroot /mnt tee /etc/systemd/system/getty@tty7.service.d/override.conf \
      < $(dirname "$0")/../src/assets/etc/systemd/system/getty@tty7.service.d/override.conf

    arch-chroot /mnt tee /etc/systemd/system/hyprland-tty7.service \
      < $(dirname "$0")/../src/assets/etc/systemd/system/hyprland-tty7.service

    arch-chroot /mnt systemctl enable hyprland-tty7.service \
      && arch-chroot /mnt systemctl disable getty@tty7.service \
      && arch-chroot /mnt systemctl disable getty@tty1.service
  ) || exit
}
