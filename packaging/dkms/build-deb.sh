#!/bin/bash
# Build a DKMS .deb for the AIC8800 driver.
# The resulting package rebuilds the module against the target machine's
# kernel on install, ships firmware + the USB mode-switch udev rule, and
# auto-loads on plug. Double-click the .deb (or: sudo apt install ./<deb>).
#
# Usage:  packaging/dkms/build-deb.sh [output-dir]
set -e

VER=6.4.3.0
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
OUTDIR="${1:-$REPO}"
STAGE="$(mktemp -d)/aic8800-dkms_${VER}_all"

mkdir -p "$STAGE/DEBIAN" "$STAGE/usr/src/aic8800-${VER}" \
         "$STAGE/lib/firmware" "$STAGE/etc/udev/rules.d"

# Driver source (top Makefile/Kconfig + both module dirs), minus build/VCS cruft.
cp -r "$REPO/drivers/aic8800/." "$STAGE/usr/src/aic8800-${VER}/"
rm -rf "$STAGE/usr/src/aic8800-${VER}/.claude"
find "$STAGE/usr/src/aic8800-${VER}" \
     \( -name '*.o' -o -name '*.ko' -o -name '*.mod' -o -name '*.mod.c' \
        -o -name '*.cmd' -o -name '.*.cmd' -o -name '*.symvers' -o -name '*.order' \
        -o -name '*.a' -o -name '*.dwo' -o -name '.gitignore' \) -delete
find "$STAGE/usr/src/aic8800-${VER}" -name '.tmp_versions' -type d -exec rm -rf {} + 2>/dev/null || true

cp "$HERE/dkms.conf"  "$STAGE/usr/src/aic8800-${VER}/dkms.conf"

# Firmware + udev rule.
cp -r "$REPO/fw/aic8800D80" "$STAGE/lib/firmware/"
cp "$REPO/tools/aic.rules"  "$STAGE/etc/udev/rules.d/aic.rules"

# Debian control metadata.
cp "$HERE/control"  "$STAGE/DEBIAN/control"
cp "$HERE/postinst" "$STAGE/DEBIAN/postinst"
cp "$HERE/prerm"    "$STAGE/DEBIAN/prerm"
cp "$HERE/conffiles" "$STAGE/DEBIAN/conffiles"
chmod 755 "$STAGE/DEBIAN/postinst" "$STAGE/DEBIAN/prerm"
SIZE=$(du -sk "$STAGE" | cut -f1)
grep -q '^Installed-Size:' "$STAGE/DEBIAN/control" || \
    sed -i "/^Description:/i Installed-Size: ${SIZE}" "$STAGE/DEBIAN/control"

OUT="$OUTDIR/aic8800-dkms_${VER}_all.deb"
dpkg-deb --build --root-owner-group "$STAGE" "$OUT"
rm -rf "$(dirname "$STAGE")"
echo "Built: $OUT"
