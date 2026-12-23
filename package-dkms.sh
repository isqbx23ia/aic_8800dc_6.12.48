#!/bin/bash
# Empacota o driver como módulo DKMS: um único pacote cobre todos os kernels
# instalados (recompila automaticamente a cada update de kernel).
#
# Uso:  ./package-dkms.sh            -> gera ../aic8800-dkms-<versão>.tar.gz
#       sudo ./install-dkms.sh       -> instala via dkms no sistema atual
set -e
cd "$(dirname "$0")"

PKG="aic8800-dkms"
VER=$(sed -n 's/^PACKAGE_VERSION="\([^"]*\)".*/\1/p' dkms.conf)
STAGE="/tmp/${PKG}-${VER}"
TARBALL="../${PKG}-${VER}.tar.gz"

echo "==> Empacotando ${PKG} v${VER}"
rm -rf "$STAGE"
mkdir -p "$STAGE/drivers/aic8800" "$STAGE/fw"

cp dkms.conf dkms_pre_build.sh aic.rules install.sh README.md "$STAGE/"
cp -r drivers/aic8800/aic_load_fw  "$STAGE/drivers/aic8800/"
cp -r drivers/aic8800/aic8800_fdrv "$STAGE/drivers/aic8800/"
cp    drivers/aic8800/Makefile     "$STAGE/drivers/aic8800/"
cp    drivers/aic8800/Kconfig      "$STAGE/drivers/aic8800/"
cp -r fw/aic8800DC                 "$STAGE/fw/"

# Remove artefatos de build anteriores
find "$STAGE" \( -name '*.o' -o -name '*.ko' -o -name '*.mod.c' \
     -o -name '.tmp_versions' -o -name 'modules.order' -o -name 'Module.symvers' \) -exec rm -rf {} + 2>/dev/null || true

chmod +x "$STAGE/dkms_pre_build.sh" "$STAGE/install.sh"

tar -czf "$TARBALL" -C /tmp "$(basename "$STAGE")"
rm -rf "$STAGE"
echo "==> OK: $TARBALL"
echo
echo "Instale com:"
echo "  sudo mkdir -p /usr/src/${PKG}-${VER}"
echo "  sudo tar -xzf ${TARBALL} -C /usr/src/${PKG}-${VER} --strip-components=1"
echo "  sudo dkms add -m ${PKG} -v ${VER}"
echo "  sudo dkms build -m ${PKG} -v ${VER} && sudo dkms install -m ${PKG} -v ${VER}"
echo "  sudo cp /usr/src/${PKG}-${VER}/fw/aic8800DC /lib/firmware/"
echo "  sudo cp /usr/src/${PKG}-${VER}/aic.rules /lib/udev/rules.d/"
