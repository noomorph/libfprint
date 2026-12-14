#!/bin/bash
# UPEK 147e:2020 with SIGFM for fprintd only. Usage: sudo ./fingerprint.sh install|enable|undo [libfprint-build-dir]
# The Ubuntu libfprint package is not replaced. Enroll again after install and after undo.
set -e
[ "$(id -u)" = 0 ] || { echo "run as root"; exit 1; }
dir=/usr/local/lib/libfprint-sigfm
dropin=/etc/systemd/system/fprintd.service.d/sigfm.conf
tlp=/etc/tlp.d/51-fingerprint.conf
case $1 in
install)
  build=${2:?give the libfprint build folder}
  apt-get install -y --no-remove fprintd libpam-fprintd >/dev/null
  install -d -m 755 $dir ${dropin%/*}
  install -o root -g root -m 644 "$build/libfprint/libfprint-2.so.2.0.0" $dir/
  ln -sfn libfprint-2.so.2.0.0 $dir/libfprint-2.so.2
  # keep the OpenCV libraries through autoremove
  ldd $dir/libfprint-2.so.2 | awk '/opencv/{print $3}' | while read -r l; do dpkg -S "$(readlink -f "$l")" | cut -d: -f1; done | sort -u | xargs apt-mark manual >/dev/null
  printf '[Service]\nEnvironment=LD_LIBRARY_PATH=%s\n' $dir > $dropin
  echo 'USB_DENYLIST="147e:2020"' > $tlp
  for d in /sys/bus/usb/devices/*; do [ "$(cat $d/idVendor 2>/dev/null)" = 147e ] && echo on > $d/power/control; done
  systemctl daemon-reload; systemctl stop fprintd
  echo installed ;;
enable)
  pam-auth-update --enable fprintd; echo "fingerprint login enabled" ;;
undo)
  pam-auth-update --disable fprintd
  rm -f $dropin $tlp; rm -rf $dir
  systemctl daemon-reload; systemctl stop fprintd
  rm -rf /var/lib/fprint/*
  echo "undone; stock library in use" ;;
*) echo "usage: $0 install|enable|undo"; exit 1 ;;
esac
