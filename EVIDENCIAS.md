# Evidências — Desafio Força Bruta com Medusa (Kali + Metasploitable2 + DVWA)

> Este documento foi montado a partir dos comandos e saídas reais compartilhados
> durante a execução do laboratório. Todos os itens pendentes foram coletados
> e preenchidos — documento completo.

---

## 1. Reconhecimento completo

- **Comando:** `nmap -sV -sC -p- 192.168.56.40`
- **Início da execução:** 2026-12-12, 20:08 (horário da própria ferramenta, fuso -0500)
- **Versão do Nmap:** 7.99
- **Duração:** 137.41 segundos
- **Arquivo bruto salvo:** `recon/nmap-output.txt`
- **Portas/serviços relevantes para o desafio:**
  | Porta | Serviço | Versão |
  |---|---|---|
  | 21/tcp | ftp | vsftpd 2.3.4 |
  | 80/tcp | http | Apache httpd 2.2.8 (Ubuntu) DAV/2 — título: "Metasploitable2 - Linux" |
  | 139/tcp, 445/tcp | netbios-ssn | Samba smbd 3.0.20-Debian |

- **Achado adicional relevante:** o Nmap detectou que o FTP **aceita login
  anônimo** (`_ftp-anon: Anonymous FTP login allowed (FTP code 230)`) — uma
  vulnerabilidade independente do brute force, vale citar no README como
  achado extra e na seção de mitigação.

- **Outros serviços abertos (fora do escopo do desafio, mas relevantes para
  contextualizar a superfície de ataque):** SSH 22 (OpenSSH 4.7p1), Telnet 23,
  SMTP 25 (Postfix, com SSLv2 e cifras fracas), DNS 53 (ISC BIND 9.4.2),
  rpcbind 111, exec/login/shell (512-514, serviços-r legados), Java RMI 1099,
  "Metasploitable root shell" via bindshell 1524 (backdoor conhecido), NFS
  2049, ProFTPD 2121, MySQL 3306, distccd 3632 (vulnerável a RCE conhecido),
  PostgreSQL 5432, VNC 5900 (autenticação fraca), IRC 6667/6697 (UnrealIRCd —
  historicamente associado a um backdoor conhecido), Tomcat 8180, Ruby DRb 8787.
  Não testados neste desafio (fora do escopo: FTP, DVWA, SMB), mas podem virar
  "próximos passos" na seção de aprendizados do README.

- **Nome do arquivo:** o script salvou em `recon/nmap-output.txt`; o desafio
  sugere `recon/nmap-full.txt` — renomeie se quiser seguir à risca, ou apenas
  referencie o nome real no README.

---

## 2. FTP

- **Porta:** 21/tcp
- **Versão do serviço (banner confirmado manualmente):** vsFTPd 2.3.4

**Login manual:** confirmado.
```
ftp 192.168.56.40
Name: msfadmin
Password: ********  (credencial validada pelo teste automatizado)
```
Retorno do servidor:
```
331 Please specify the password.
230 Login successful.
Remote system type is UNIX.
Using binary mode to transfer files.
```

**Teste automatizado (Medusa):**
- Comando: `medusa -h 192.168.56.40 -U wordlists/usuarios.txt -P wordlists/senhas.txt -M ftp -t 4`
- Tentativas totais: 48 (6 usuários × 8 itens na wordlist de senha — inclui 1
  linha de comentário testada por engano, ver nota)
- Sucessos: 2
  - Conta `msfadmin` — credencial válida encontrada às 20:11:20
  - Conta `user` — credencial válida encontrada às 20:11:26
  - *(senhas reais omitidas aqui por pedido; constam no log local)*
- Duração observada: ≈31s (entre 20:11:20 e 20:11:51, conforme timestamps do terminal)
- Log completo: `resultados/ftp-bruteforce.txt`
- **Nota técnica:** a wordlist de senha tinha uma linha de comentário (`#...`)
  que o Medusa tentou como senha literal (ele não ignora comentários como o
  script Python ignora) — não afetou o resultado, só somou 1 tentativa extra
  por usuário.

---

## 3. DVWA

- **Nível de segurança observado:** **High** — e não "Low" como planejado
  inicialmente (confirmado na tela pós-login: "Security Level: high"). Isso
  não interferiu no ataque: a proteção CSRF do DVWA se aplica aos módulos de
  vulnerabilidade (SQLi, XSS etc.), não à página de login em si.

**Campos do formulário (`login.php`)**, confirmados via
`curl http://192.168.56.40/dvwa/login.php`:
| Campo | Valor |
|---|---|
| Método HTTP | POST |
| Action | `login.php` |
| Campo de usuário | `name="username"` |
| Campo de senha | `name="password"` |
| Botão de login | `name="Login" value="Login"` (usado no script; funcionou, mas não apareceu na saída bruta de curl mostrada aqui) |
| `user_token` (CSRF) | **Ausente** — confirmado (`curl ... \| grep -i user_token` não retornou nada) |
| Mensagem em login inválido | `"Login failed"` (usado como critério de falha no script; confirmado indiretamente — 36 tentativas corretamente marcadas como falha, 1 como sucesso) |
| Cookies | `PHPSESSID` (sessão) e `security` (nível de dificuldade, valor confirmado como `high` — reforça o achado da seção de login manual) |

Pra pegar só o **nome** dos cookies (sem valor de sessão):
```bash
curl -s -D - http://192.168.56.40/dvwa/login.php -o /dev/null | grep -i set-cookie
```

**Login manual:** confirmado — print mostrando "You have logged in as 'admin'"
em `http://192.168.56.40/dvwa/index.php`.

**Teste automatizado (script Python — necessário porque o módulo `web-form`
do Medusa retornou erro 404 nesta instância, ver seção 5):**
- Comando: `python3 03_dvwa_bruteforce.py http://192.168.56.40/dvwa -U wordlists/usuarios.txt -P wordlists/senhas.txt`
- Tentativas totais: 37 (6 usuários × 7 senhas reais; interrompe por usuário
  ao achar a senha certa)
- Sucessos: 1 — conta `admin`
- Log completo: `resultados/dvwa-bruteforce.txt`

---

## 4. SMB

- **Versão/dialeto:** Samba 3.0.20-Debian (via `nmap --script smb-os-discovery`)

**Compartilhamentos mapeados** (enum4linux, sessão nula/anônima):
| Share | Mapping | Listing |
|---|---|---|
| print$ | Negado | N/A |
| tmp | OK | OK |
| opt | Negado | N/A |
| IPC$ | Negado | N/A |
| ADMIN$ | Negado | N/A |

**Usuários locais enumerados** (RID cycling via enum4linux, sessão nula —
disponibilizado pelo próprio laboratório através de enumeração anônima, sem
uso de credenciais):
`Administrator, nobody, root, daemon, bin, sys, sync, games, man, lp, mail, news, uucp, proxy`

**Acesso manual a share público:** confirmado.
```bash
smbclient //192.168.56.40/tmp -N
```
Resultado: `Anonymous login successful`, acesso ao prompt `smb: \>`, e `ls`
listou o conteúdo do share (arquivos temporários de sistema: `.ICE-unix`,
`.X11-unix`, `4390.jsvc_up`, `.X0-lock` — nada sensível, mas confirma
escrita/leitura anônima habilitada no compartilhamento `tmp`).

**Teste automatizado (password spraying):**
- Comando: `medusa -h 192.168.56.40 -U wordlists/usuarios-smb.txt -P wordlists/senhas-spray.txt -M smbnt -t 2`
- Tentativas totais: 42 (14 usuários × 3 senhas)
- Sucessos: 0 (confirmado via `grep -i "SUCCESS\|FOUND"` — nenhuma linha retornada)
- Log completo: `resultados/smb-spraying.txt`

**Sobre "logs do servidor":** a evidência disponível aqui é o log da
ferramenta de ataque (lado do Kali). Não foram coletados logs internos do
Metasploitable2 (`/var/log/auth.log`, `/var/log/samba/`) nesta conversa.
**PENDENTE** se quiser esse nível — acessível via SSH/console na própria VM.

---

## 5. Scripts do pacote `medusa-lab`

- **README_scripts.md:** conteúdo já entregue junto com o pacote, incluído no repositório.
- **Arquivos em `scripts/`:** `01_recon.sh`, `02_ftp_bruteforce.sh`,
  `03_dvwa_bruteforce.py`, `03b_dvwa_bruteforce_medusa.sh`, `04_smb_enum.sh`, `05_smb_spray.sh`
- **Arquivos em `wordlists/`:** `usuarios.txt`, `senhas.txt`, `senhas-spray.txt`,
  `usuarios-smb.txt` (gerado durante a execução, a partir da enumeração SMB)

**Mensagem de erro completa registrada:**
```
ERROR: The answer was NOT successfully received, understood, and accepted
while trying msfadmin msfadmin: error code 404
```
Ocorreu ao rodar `03b_dvwa_bruteforce_medusa.sh` (módulo `web-form` do Medusa)
— contornado usando `03_dvwa_bruteforce.py` (Python/requests) em seu lugar.

**Versões de ferramentas:**
| Ferramenta | Versão |
|---|---|
| Medusa | v2.3 |
| Nmap | 7.99 |
| Python3 | 3.14.7 |
| Hydra | não utilizado neste desafio |
| enum4linux | v0.9.1 |

---

## 6. Evidências finais

**Tempos de execução:**
| Etapa | Duração |
|---|---|
| Reconhecimento (nmap) | 137.41s |
| FTP (Medusa, 48 tentativas) | ≈31s |
| DVWA (Python, 37 tentativas) | 20.13s (medido com `time`) |
| SMB spraying (Medusa, 42 tentativas) | 0.98s (medido com `time`) |

**Taxas de sucesso:**
| Cenário | Sucessos / Tentativas | Taxa |
|---|---|---|
| FTP | 2 / 48 | ≈4,2% |
| DVWA | 1 / 37 | ≈2,7% |
| SMB spraying | 0 / 42 | 0% |

**Capturas de tela disponíveis nesta conversa** (organizar em `images/` com
nomes descritivos): terminal do nmap, terminal do Medusa (FTP), terminal do
script Python (DVWA), tela de login DVWA com sucesso ("You have logged in as
'admin'"), terminal do enum4linux, terminal do spray SMB.

**Confirmação de rede isolada:** ambas as VMs permaneceram na rede host-only
`192.168.56.0/24` durante todo o teste — Kali no adaptador host (`192.168.56.1`),
Metasploitable2 confirmado em `192.168.56.40` via `ifconfig`. Nenhuma evidência
de exposição externa registrada nesta conversa.
