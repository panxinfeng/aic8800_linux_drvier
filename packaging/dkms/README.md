# AIC8800 DKMS package

Builds a `.deb` that installs the AIC8800 USB Wi-Fi driver via **DKMS**, so the
kernel module is recompiled automatically for whatever kernel the target machine
runs (survives kernel upgrades, portable across machines). The package also ships
the device firmware and the USB mode-switch udev rule, and the driver auto-loads
on plug via the kernel module alias table.

## Build the package

```bash
./packaging/dkms/build-deb.sh            # writes aic8800-dkms_<ver>_all.deb to repo root
./packaging/dkms/build-deb.sh /some/dir  # or choose an output directory
```

Only `dpkg-deb` is needed to build (no root). The package itself depends on
`dkms`, `make`, `gcc`, and kernel headers on the install target.

## Install on any Ubuntu machine

Double-click the `.deb` in the file manager, or:

```bash
sudo apt install ./aic8800-dkms_6.4.3.0_all.deb
```

`apt` pulls in `dkms` and the build tools. On install, DKMS compiles the driver
for the running kernel and installs it. Plug in the adapter (or reboot) — it
comes up automatically.

Prerequisite: the matching kernel headers must be present, e.g.
`sudo apt install linux-headers-$(uname -r)`.

## Uninstall

```bash
sudo apt remove aic8800-dkms
```

## Contents

| File | Purpose |
|------|---------|
| `dkms.conf` | DKMS build recipe (drives the top-level Makefile, both modules) |
| `control` | Debian package metadata / dependencies |
| `postinst` / `prerm` | Run `dkms add/build/install` and `dkms remove` |
| `conffiles` | Marks the udev rule as a config file |
| `build-deb.sh` | Assembles source + firmware + udev rule into the `.deb` |
