#!/usr/bin/env bash
# Reconhecimento com Nmap - laboratorio isolado (Kali -> Metasploitable2)
# Uso: ./01_recon.sh <IP-alvo>

set -euo pipefail
TARGET="${1:?Uso: $0 <IP-alvo>}"

mkdir -p recon
nmap -sV -sC -p- -oN "recon/nmap-output.txt" "$TARGET"

echo
echo "[*] Saida completa salva em recon/nmap-output.txt"
echo "[*] Portas de interesse para o desafio: 21 (FTP), 80 (HTTP/DVWA), 139/445 (SMB)"
