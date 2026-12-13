# Autenticação web do DVWA

O Chromium no Kali confirmou uma autenticação com a conta padrão no DVWA v1.0.7. O navegador passou de `/dvwa/login.php` para `/dvwa/index.php` e exibiu a opção de sair. [Registro da validação](../dvwa-setup.md)

## Cookies e CSRF

O levantamento anterior não verificou se esta instalação usa um token CSRF dinâmico nem como o token se relaciona com a sessão. Um cookie de sessão permite que o servidor associe requisições ao mesmo navegador. Um token anti-CSRF validado no servidor ajuda a impedir que outro site induza o navegador a enviar uma solicitação de login. A proteção contra adivinhação de senhas depende de controles sobre as tentativas de autenticação.

## Mitigações

1. **Limitar tentativas no servidor.** Combinar limites por conta e por origem, aplicar atrasos progressivos e usar bloqueios temporários. Registrar falhas e gerar alertas para volumes anormais.
2. **Exigir MFA e substituir credenciais padrão.** Priorizar MFA para contas administrativas. Usar CAPTCHA como controle adicional quando houver sinais de automação.
3. **Proteger a sessão e validar CSRF.** Usar HTTPS, marcar cookies de sessão como `Secure`, `HttpOnly` e com uma política `SameSite` adequada. Rotacionar o identificador de sessão após autenticar e validar tokens anti-CSRF no servidor.

## Registro de execução

Nenhum teste automatizado de senhas foi executado. O registro disponível é o login único realizado durante a configuração do laboratório.
