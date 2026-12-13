# Scripts do laboratório — desafio Medusa / força bruta

Conjunto de scripts para o desafio de bootcamp (Kali Linux + Medusa contra
Metasploitable2/DVWA), pensado para rodar dentro da VM Kali, na rede
host-only isolada do laboratório.

## Estrutura

```
medusa-lab/
├── wordlists/
│   ├── usuarios.txt        # usuarios conhecidos (Metasploitable2/DVWA)
│   ├── senhas.txt          # senhas comuns/padrao
│   └── senhas-spray.txt    # poucas senhas, para password spraying SMB
├── scripts/
│   ├── 01_recon.sh
│   ├── 02_ftp_bruteforce.sh
│   ├── 03_dvwa_bruteforce.py       # recomendado (lida com token CSRF)
│   ├── 03b_dvwa_bruteforce_medusa.sh  # alternativa, so sem token CSRF
│   ├── 04_smb_enum.sh
│   └── 05_smb_spray.sh
└── README_scripts.md
```

## Ordem de execução

Rode tudo de dentro de `scripts/`, passando o IP da VM alvo (Metasploitable2):

```bash
cd medusa-lab/scripts
chmod +x *.sh

./01_recon.sh 192.168.56.101
./02_ftp_bruteforce.sh 192.168.56.101

# Antes de rodar o DVWA: confirme no "Ver codigo-fonte" de login.php se
# existe um campo hidden "user_token". Se existir, use o script Python:
pip install requests --break-system-packages
python3 03_dvwa_bruteforce.py http://192.168.56.101/dvwa -U ../wordlists/usuarios.txt -P ../wordlists/senhas.txt

# Se NAO existir user_token no form, pode usar o Medusa puro:
./03b_dvwa_bruteforce_medusa.sh 192.168.56.101

./04_smb_enum.sh 192.168.56.101
# -> edite wordlists/usuarios-smb.txt com os usuarios encontrados
./05_smb_spray.sh 192.168.56.101
```

## Validação manual (importante para o desafio)

Depois de cada etapa, valide manualmente o acesso encontrado e documente a
prova (comando + retorno):

- FTP: `ftp 192.168.56.101` com as credenciais encontradas
- DVWA: login pelo navegador com as credenciais encontradas
- SMB: `smbclient -L //192.168.56.101/ -U <usuario>%<senha>`

## Recomendações de mitigação (para o README final do repositório)

- **FTP**: desabilitar contas/senhas padrão, usar SFTP/FTPS em vez de FTP
  em texto claro, bloqueio de conta após N tentativas, fail2ban.
- **Login web (DVWA)**: CAPTCHA após algumas tentativas, limitação de taxa
  (rate limiting), bloqueio progressivo de IP/conta, MFA, validação correta
  de token anti-CSRF.
- **SMB**: desabilitar SMBv1, exigir SMB signing, política de senha forte,
  MFA, auditoria/alerta de múltiplas tentativas de login em múltiplas contas
  (padrão típico de password spraying), bloqueio de conta com janela de
  tempo (evita tanto brute force quanto spraying).

## Observação

Todos esses scripts assumem um ambiente de laboratório isolado (rede
host-only) contra máquinas de sua propriedade, configuradas especificamente
para esse fim educacional (Metasploitable2 e DVWA). Não use contra qualquer
sistema que não seja seu ou que você não tenha autorização explícita para
testar.
