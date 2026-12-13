#!/usr/bin/env bash
# Enumeracao de usuarios/compartilhamentos SMB - laboratorio isolado
# Uso: ./04_smb_enum.sh <IP-alvo>

set -euo pipefail
TARGET="${1:?Uso: $0 <IP-alvo>}"

mkdir -p resultados

echo "[*] Enumerando compartilhamentos e usuarios via nmap scripts..."
nmap -p139,445 --script smb-enum-shares,smb-enum-users "$TARGET" \
  | tee "resultados/smb-enum-nmap.txt"

echo
echo "[*] Enumerando com enum4linux (se instalado)..."
if command -v enum4linux >/dev/null 2>&1; then
  enum4linux -a "$TARGET" | tee "resultados/smb-enum-enum4linux.txt"
else
  echo "enum4linux nao encontrado. Instale com: sudo apt install enum4linux"
fi

echo
echo "[*] Revise resultados/smb-enum-*.txt e monte a lista de usuarios encontrados"
echo "    em ../wordlists/usuarios-smb.txt (um usuario por linha)."
