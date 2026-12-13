# Inventário de portas do Metasploitable 2

O teste partiu do Kali (`192.168.56.30`) pela interface `eth0` e consultou apenas o Metasploitable 2 (`192.168.56.40`) na rede Host-Only. As quatro portas TCP testadas responderam como abertas.

```bash
nmap -n -sT -p 21,80,139,445 192.168.56.40
```

| Porta | Resultado do Nmap | Relevância didática |
| --- | --- | --- |
| `21/tcp` | `open ftp` | Permite discutir autenticação em um protocolo legado e o risco de transmitir credenciais sem proteção no FTP convencional. |
| `80/tcp` | `open http` | Hospeda o DVWA v1.0.7, confirmado separadamente pelo Chromium no Kali. O DVWA permite estudar autenticação e gerenciamento de sessões em aplicações web. |
| `139/tcp` | `open netbios-ssn` | Porta associada a sessões NetBIOS. Ajuda a distinguir o transporte legado de compartilhamento de arquivos do SMB direto. |
| `445/tcp` | `open microsoft-ds` | Porta normalmente usada por SMB direto sobre TCP. Serve para discutir permissões de compartilhamento e exposição de serviços na rede. |

O teste confirmou abertura TCP. Os nomes do Nmap refletem a associação convencional de cada porta. A versão do DVWA vem da validação no navegador. Este inventário não identifica versões dos demais serviços, dialetos SMB ou vulnerabilidades.

[Saída bruta do Nmap](nmap-output.txt) · [Validação do DVWA](../dvwa-setup.md)
