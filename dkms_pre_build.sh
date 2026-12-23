#!/bin/bash
# PRE_BUILD hook do DKMS: valida a versão do kernel-alvo.
# O driver cobre kernels 3.10 .. 6.16 (verificações LINUX_VERSION_CODE no fonte).
# Ordem de prioridade:
#   1) argumento posicional ($1) — é assim que o DKMS chama via PRE_BUILD
#   2) variável de ambiente AIC_KVER / KERNEL_VERSION — útil para testes locais
#   3) uname -r (kernel em execução)
KVER="${1:-${AIC_KVER:-${KERNEL_VERSION:-}}}"
if [ -z "$KVER" ]; then KVER=$(uname -r); fi

MAJOR=$(echo "$KVER" | cut -d. -f1)
MINOR=$(echo "$KVER" | cut -d. -f2)

fail() { echo "ERRO dkms_pre_build: $*" >&2; exit 1; }

[ -z "$MAJOR" ] && fail "não foi possível determinar a versão do kernel ($KVER)"

if [ "$MAJOR" -lt 3 ] || { [ "$MAJOR" -eq 3 ] && [ "${MINOR:-0}" -lt 10 ]; }; then
    fail "kernel $KVER < 3.10 não é suportado por este driver"
fi

if [ "$MAJOR" -gt 6 ] || { [ "$MAJOR" -eq 6 ] && [ "${MINOR:-0}" -gt 16 ]; }; then
    echo "AVISO dkms_pre_build: kernel $KVER > 6.16 — sem retrocompatibilidade testada;" >&2
    echo "AVISO: a compilação pode falhar. Verifique drivers/aic8800/*/rwnx_compat.h." >&2
fi

exit 0
