![Python](https://img.shields.io/badge/Python-3.10+-blue?logo=python&logoColor=white)
![Kali Linux](https://img.shields.io/badge/Kali%20Linux-OS-557C94?logo=kalilinux&logoColor=white)
![Medusa](https://img.shields.io/badge/Medusa-v2.3-c1121f)
![Nmap](https://img.shields.io/badge/Nmap-7.99-2e7d32)
![DVWA](https://img.shields.io/badge/DVWA-Target-orange)
![Samba/SMB](https://img.shields.io/badge/Samba%2FSMB-3.0.20-6c757d)
![MITRE ATT&CK](https://img.shields.io/badge/MITRE%20ATT%26CK-T1110%20Brute%20Force-000000)

# Força Bruta com Medusa — Kali Linux vs. Metasploitable2 / DVWA

> **Aviso de uso ético:** todos os testes deste repositório foram executados
> em um laboratório **isolado** (rede host-only `192.168.56.0/24`), contra
> máquinas virtuais de minha propriedade, configuradas especificamente para
> fins educacionais (Metasploitable2 e DVWA — ambos são projetos open-source
> *intencionalmente vulneráveis*, feitos para treino de segurança ofensiva).
> Nenhum sistema de terceiros foi acessado. Não utilize essas técnicas contra
> qualquer sistema que não seja seu ou para o qual você não tenha autorização
> explícita.

## Sobre o desafio

Projeto desenvolvido como parte de um bootcamp de cibersegurança (DIO),
com o objetivo de implementar, documentar e compartilhar testes práticos de
força bruta usando **Kali Linux** e **Medusa**, contra ambientes vulneráveis
de treino, exercitando tanto o lado ofensivo (execução dos ataques) quanto o
defensivo (análise das causas e recomendações de mitigação).

## Ambiente

| Componente | Detalhe |
|---|---|
| Atacante | Kali Linux (VirtualBox) |
| Alvo | Metasploitable2 — `192.168.56.40` |
| Rede | Host-only isolada, `192.168.56.0/24` |
| Serviços testados | FTP (21), Login web — DVWA (80), SMB (139/445) |

A topologia garante que nenhum tráfego de ataque saia da rede virtual —
ambas as VMs ficam isoladas da rede local e da internet durante os testes.

## Reconhecimento

```
nmap -sV -sC -p- 192.168.56.40
```

Varredura completa (65535 portas) identificou, entre outros serviços, os três
alvos do desafio:

| Porta | Serviço | Versão |
|---|---|---|
| 21/tcp | FTP | vsftpd 2.3.4 |
| 80/tcp | HTTP (DVWA) | Apache 2.2.8 (Ubuntu) |
| 139/445 tcp | SMB | Samba smbd 3.0.20-Debian |

**Achado adicional:** o Nmap identificou que o FTP aceita **login anônimo**
(`Anonymous FTP login allowed`) — uma vulnerabilidade independente do brute
force, mas que merece destaque: um atacante nem precisaria de credenciais
válidas para acessar o serviço.

A varredura revelou dezenas de outros serviços antigos e vulneráveis
(Telnet, um backdoor conhecido em um "root shell" na porta 1524, distccd
vulnerável a RCE, UnrealIRCd, VNC com autenticação fraca, etc.) — fora do
escopo deste desafio, mas que ilustram bem por que o Metasploitable2 é usado
como alvo de treino: é uma superfície de ataque intencionalmente ampla.

Saída completa: [`recon/nmap-output.txt`](recon/nmap-output.txt).

## Cenário 1 — Força bruta em FTP

**Objetivo:** validar a robustez de autenticação do serviço FTP contra
tentativas automatizadas de credenciais comuns.

```bash
medusa -h 192.168.56.40 -U wordlists/usuarios.txt -P wordlists/senhas.txt -M ftp -t 4
```

- **Tentativas:** 48 (6 usuários × 8 itens de senha)
- **Resultado:** 2 contas comprometidas (`msfadmin`, `user`) — credenciais
  padrão/fracas conhecidas do Metasploitable2
- **Duração:** ≈31 segundos
- **Taxa de sucesso:** 2/48 ≈ 4,2%
- **Validação manual:** login confirmado via `ftp 192.168.56.40` →
  `230 Login successful.`

**Mitigação recomendada:**
- Desabilitar login FTP anônimo e contas com senha padrão/fraca.
- Preferir SFTP/FTPS no lugar de FTP em texto claro.
- Bloqueio de conta após N tentativas falhas (ex.: `fail2ban`).
- Monitorar e alertar múltiplas tentativas de autenticação em curto período.

## Cenário 2 — Automação de login no DVWA

**Objetivo:** automatizar tentativas de login no formulário web do DVWA,
simulando um brute force contra uma aplicação real.

Formulário (`login.php`) analisado previamente:
- Método `POST`, campos `username` / `password`, botão `Login`
- **Sem token anti-CSRF** (`user_token`) na própria tela de login — a
  proteção CSRF do DVWA atua nos módulos internos de vulnerabilidade, não no
  login público
- Cookies: `PHPSESSID` (sessão) e `security` (nível de dificuldade ativo)

Como o módulo `web-form` do Medusa retornou erro (`404`) ao processar o
formulário nesta instância, a automação foi feita com um script Python
(`requests`), mais robusto a esse tipo de particularidade:

```bash
python3 scripts/03_dvwa_bruteforce.py http://192.168.56.40/dvwa \
  -U wordlists/usuarios.txt -P wordlists/senhas.txt
```

- **Tentativas:** 37 (interrompe por usuário ao achar a senha certa)
- **Resultado:** conta `admin` comprometida (`admin:password` — credencial
  padrão de fábrica do DVWA)
- **Duração:** 20,13s (medido)
- **Taxa de sucesso:** 1/37 ≈ 2,7%
- **Validação manual:** login confirmado no navegador — "You have logged in
  as 'admin'"
- **Observação:** o nível de segurança do DVWA estava em **High** no momento
  do teste (não "Low" como planejado inicialmente) — não impactou o
  resultado, pois a página de login não é protegida por nenhum nível.

**Mitigação recomendada:**
- Implementar CAPTCHA após algumas tentativas falhas.
- Rate limiting e bloqueio progressivo por IP/conta.
- Autenticação multifator (MFA).
- Trocar credenciais padrão imediatamente após a instalação.
- Validar corretamente tokens anti-CSRF em todos os formulários sensíveis,
  incluindo o de login.

## Cenário 3 — Enumeração e Password Spraying em SMB

**Objetivo:** enumerar usuários/compartilhamentos via SMB e testar poucas
senhas comuns contra muitos usuários (password spraying), técnica que evita
bloqueio de conta por excesso de tentativas no mesmo usuário.

**Enumeração** (sessão nula/anônima, `enum4linux`):
- Versão identificada: Samba 3.0.20-Debian
- Compartilhamentos: `tmp` acessível anonimamente (leitura confirmada via
  `smbclient //192.168.56.40/tmp -N`); `print$`, `opt`, `IPC$`, `ADMIN$`
  negados
- Usuários locais enumerados via RID cycling: `Administrator`, `nobody`,
  `root`, `daemon`, `bin`, `sys`, `sync`, `games`, `man`, `lp`, `mail`,
  `news`, `uucp`, `proxy`

**Password spraying:**
```bash
medusa -h 192.168.56.40 -U wordlists/usuarios-smb.txt -P wordlists/senhas-spray.txt -M smbnt -t 2
```
- **Tentativas:** 42 (14 usuários × 3 senhas)
- **Resultado:** nenhuma credencial válida encontrada
- **Duração:** 0,98s
- **Taxa de sucesso:** 0%

Resultado negativo também é um dado relevante: mostra que contas de sistema
(que normalmente não têm login interativo habilitado) resistiram ao
spraying, ao contrário das contas de usuário "de verdade" comprometidas no
cenário FTP.

**Mitigação recomendada:**
- Desabilitar SMBv1 e exigir SMB signing (aqui já reportado como
  `message_signing: disabled` — configuração arriscada).
- Restringir ou desabilitar sessões nulas/anônimas (usadas aqui para
  enumerar usuários e acessar o compartilhamento `tmp`).
- Política de senha forte + MFA.
- Auditoria de múltiplas tentativas de login em múltiplas contas (padrão
  típico de spraying) e bloqueio com janela de tempo.

## Estrutura do repositório

```
.
├── README.md                  # este arquivo
├── EVIDENCIAS.md               # evidências técnicas detalhadas (comandos, logs, timestamps)
├── scripts/
│   ├── 01_recon.sh
│   ├── 02_ftp_bruteforce.sh
│   ├── 03_dvwa_bruteforce.py
│   ├── 03b_dvwa_bruteforce_medusa.sh
│   ├── 04_smb_enum.sh
│   ├── 05_smb_spray.sh
│   └── recon/, resultados/     # saídas geradas pelos scripts
└── wordlists/
    ├── usuarios.txt
    ├── senhas.txt
    ├── senhas-spray.txt
    └── usuarios-smb.txt
```

## Aprendizados

A parte mais desafiadora não foi o ataque em si — Medusa e Python resolvem
isso rapidamente —, mas lidar com as particularidades de cada serviço: o
módulo `web-form` do Medusa não se adaptou bem ao formulário do DVWA
(erro 404), o que exigiu trocar de ferramenta e escrever uma automação
própria em Python. Isso reforçou uma lição prática de pentest: nem sempre a
ferramenta "padrão" funciona de primeira, e entender o protocolo por trás
(HTTP, cookies, tokens) é o que realmente resolve o problema, não decorar
comandos.

Do lado defensivo, o exercício deixou claro como **credenciais padrão** e
**sessões anônimas habilitadas** (FTP anônimo, SMB com sessão nula) são, na
prática, os vetores mais simples e mais comuns de comprometimento — muito
antes de qualquer exploit sofisticado. A maior parte das mitigações listadas
aqui não exige ferramentas caras, só configuração básica bem feita.

## Ferramentas e versões utilizadas

| Ferramenta | Versão |
|---|---|
| Nmap | 7.99 |
| Medusa | v2.3 |
| Python3 | 3.14.7 |
| enum4linux | v0.9.1 |

## Referências

- [Medusa — documentação oficial](http://www.foofus.net/jmk/medusa/medusa.html)
- [DVWA — Damn Vulnerable Web Application](http://www.dvwa.co.uk/)
- [Nmap — manual oficial](https://nmap.org/book/)
- [Kali Linux](https://www.kali.org/)

