# FTP no Metasploitable 2

O inventário anterior confirmou que a porta `21/tcp` de `192.168.56.40` está aberta na rede Host-Only. [Saída do Nmap](../recon/nmap-output.txt)

O teste com Medusa e a validação de credenciais não foram executados. Comando de teste, tempo de execução e taxa de sucesso não estão disponíveis.

## Medidas de mitigação

1. **Migrar para SFTP.** Desativar o FTP em texto claro e o acesso anônimo. Preferir autenticação por chaves SSH quando apropriado.
2. **Substituir credenciais padrão.** Usar credenciais exclusivas e remover contas sem uso. Restringir o acesso de cada conta aos diretórios necessários.
3. **Limitar tentativas e monitorar falhas.** Aplicar atrasos progressivos ou bloqueios temporários após falhas repetidas, com limites por conta e por origem. Centralizar os registros de autenticação e alertar sobre picos de falhas.
