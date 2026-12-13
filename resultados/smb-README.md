# Autenticação SMB no Metasploitable 2

O Nmap confirmou `139/tcp` (`netbios-ssn`) e `445/tcp` (`microsoft-ds`) abertas em `192.168.56.40`, no segmento Host-Only. O teste registrou abertura TCP. A versão do SMB e os compartilhamentos disponíveis seguem sem verificação. [Saída bruta do Nmap](../recon/nmap-output.txt)

## Diferença observável nos logs

A força bruta concentrada costuma gerar muitas falhas em uma única conta. O password spraying distribui as falhas por várias contas. Com poucas falhas por usuário, o padrão pode passar despercebido por um controle que observa somente o contador individual de cada conta. Uma regra de detecção deve correlacionar falhas por origem, serviço e quantidade de contas distintas no mesmo intervalo.

## Recomendações

1. **Reduzir o risco de senhas previsíveis.** Exigir senhas longas e exclusivas, bloquear senhas conhecidas por vazamentos e remover contas padrão ou sem uso. Aplicar MFA na camada de acesso que o suporte, como a VPN usada para chegar à rede de arquivos.
2. **Auditar autenticação.** Centralizar os registros do servidor SMB e alertar sobre falhas distribuídas por várias contas, assim como sucessos que ocorram logo após um conjunto de falhas. Registrar origem, conta, horário e resultado da autenticação.
3. **Endurecer o protocolo.** Desativar SMBv1, exigir assinatura SMB onde houver suporte e limitar o acesso às redes e aos clientes autorizados. A assinatura protege a integridade do tráfego SMB.

## Registro de execução

O comando registrado para esta etapa de inventário é `nmap -n -sT -p 21,80,139,445 192.168.56.40`, executado anteriormente a partir do Kali. A enumeração de contas e compartilhamentos, o spraying e a validação de acesso não foram executados. Não há lista de usuários ou senhas nem saída do Medusa.
