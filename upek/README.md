# UPEK 147e:2020 (ThinkPad W530) fingerprint login on Ubuntu 24.04

`upektc_img` matching with SIGFM. The script gives this library to `fprintd` only;
the Ubuntu `libfprint` package stays installed.

## Build

```bash
sudo apt install git meson ninja-build g++ pkg-config libglib2.0-dev libgusb-dev libgudev-1.0-dev libopencv-dev doctest-dev
git clone -b upek-147e2020 https://github.com/noomorph/libfprint.git && cd libfprint
meson setup build -Ddrivers=upektc_img -Ddoc=false -Dintrospection=false -Dgtk-examples=false -Dudev_rules=disabled -Dudev_hwdb=disabled
ninja -C build
```

## Install

```bash
sudo upek/fingerprint.sh install "$PWD/build"
fprintd-enroll
fprintd-verify
sudo upek/fingerprint.sh enable     # sudo, password dialogs, lock screen, login
```

## Undo

```bash
sudo upek/fingerprint.sh undo
```
