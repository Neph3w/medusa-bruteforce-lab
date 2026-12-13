# DVWA no laboratório VirtualBox

## Instalação e acesso

O `Metasploitable2-Lab` já inclui o DVWA v1.0.7. A aplicação respondeu pelo adaptador Host-Only do laboratório (`192.168.56.0/24`). A instalação existente dispensou o uso de Docker. A configuração da rede está em [ambiente-setup.md](ambiente-setup.md).

| Item | Resultado |
| --- | --- |
| Origem | Chromium executado dentro de `Kali-Lab` (`192.168.56.30`) |
| Aplicação | `http://192.168.56.40/dvwa/` |
| Página de login | `http://192.168.56.40/dvwa/login.php` |
| Página após autenticação | `http://192.168.56.40/dvwa/index.php` |

## Validação

1. Consultei a URL inicial a partir do Kali. O servidor respondeu com HTTP `302` e redirecionou para `/dvwa/login.php`.
2. Abri o endereço no Chromium em modo headless dentro do Kali. O navegador exibiu o título `Damn Vulnerable Web App (DVWA) - Login`.
3. Fiz um único login com a conta padrão `admin` / `password` em um perfil temporário. O Chromium abriu a página de boas-vindas, cujo título identificava a versão `v1.0.7`, e confirmou a presença da opção de sair.

## Escopo da configuração

A validação cobriu o acesso e uma autenticação bem-sucedida. A alteração do nível para `low` e o levantamento de dados do formulário e da sessão para automatizar tentativas de senha ficaram fora dessa validação.
