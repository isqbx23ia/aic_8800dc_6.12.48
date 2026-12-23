#!/bin/bash
# Instala/atualiza o pacote DKMS no sistema atual.
# Requer: dkms, headers do(s) kernel(s) (linux-headers / kernel-devel).
set -e
cd "$(dirname "$0")"

VER=$(sed -n 's/^PACKAGE_VERSION="\([^"]*\)".*/\1/p' dkms.conf)
PKG="aic8800-dkms"
SRC="/usr/src/${PKG}-${VER}"

command -v dkms >/dev/null || { echo "ERRO: dkms não instalado (apt install dkms / dnf install dkms)"; exit 1; }
[ -d "/lib/modules/$(uname -r)/build" ] || echo "AVISO: headers de $(uname -r) ausentes; instale linux-headers/kernel-devel antes do build."

# Firmware primeiro (o README avisa: firmware errado pode congelar o sistema)
rm -rf /lib/firmware/aic8800*
cp -r ./fw/aic8800DC /lib/firmware/
cp -f ./aic.rules /lib/udev/rules.d/

# Remover instalação manual antiga em kernel/drivers/... se existir
rm -f /lib/modules/$(uname -r)/kernel/drivers/net/wireless/aic8800/aic_*.ko 2>/dev/null || true

dkms remove -m "$PKG" -v "$VER" --all 2>/dev/null || true
mkdir -p "$SRC"
cp -a dkms.conf dkms_pre_build.sh aic.rules install.sh README.md fw "$SRC/"
mkdir -p "$SRC/drivers"
cp -a drivers/aic8800 "$SRC/drivers/"

dkms add    -m "$PKG" -v "$VER"
dkms build  -m "$PKG" -v "$VER"
dkms install --force -m "$PKG" -v "$VER"

modprobe cfg80211 2>/dev/null || true
modprobe aic_load_fw
modprobe aic8800_fdrv
depmod -a

echo "==> ${PKG}-${VER} instalado para $(uname -r)."
echo "==> Builds automáticos ocorrerão em todo update de kernel (AUTOINSTALL=yes)."
echo "==> Teste: lsmod | grep aic && dmesg | tail"
