# Laboratório VirtualBox

Configuração em 12/12/2026 no Windows, com VirtualBox `7.2.22r175245`.

## Rede Host-Only

- Adaptador VirtualBox `VirtualBox Host-Only Ethernet Adapter`, identificado como `Ethernet 3` no Windows.
- Sub-rede `192.168.56.0/24`, máscara `255.255.255.0` e endereço do host `192.168.56.1`.
- Servidor DHCP do VirtualBox em `192.168.56.100`, com faixa dinâmica de `192.168.56.101` a `192.168.56.254`. As reservas do laboratório ficam fora da faixa dinâmica. As opções DHCP 3 e 6 são suprimidas nas reservas para omitir gateway e DNS.
- O host Windows participa do segmento. A inspeção mostrou encaminhamento IPv4 e IPv6 desativado nessa interface e serviços `SharedAccess` e `RemoteAccess` parados. A LAN observada estava em `192.168.100.0/24`.

## Máquinas virtuais

| VM | Sistema e disco | vCPU | RAM | VRAM | IPv4 confirmado |
| --- | --- | ---: | ---: | ---: | --- |
| `Kali-Lab` | Kali Linux 2026.3 amd64, VDI de 82.015 MiB | 2 | 2048 MiB | 128 MiB | `192.168.56.30/24` |
| `Metasploitable2-Lab` | Metasploitable 2.0.0, VMDK de 8192 MiB em IDE PIIX4 | 1 | 1024 MiB | 16 MiB | `192.168.56.40/24` |

## Passos executados

1. Consultei o inventário com `VBoxManage list vms`, `list hostonlyifs` e `list dhcpservers`. Duas VMs antigas estavam registradas como inacessíveis e os caminhos registrados estavam ausentes. Preservei esses registros e reaproveitei a rede Host-Only existente.
2. Baixei os arquivos oficiais para `imagens` com `curl.exe`, usando a extensão `.part` até a transferência terminar, e conferi os valores publicados com `Get-FileHash -Algorithm SHA256`.

| Arquivo | SHA-256 |
| --- | --- |
| `kali-linux-2026.3-virtualbox-amd64.7z` | `84863c4fa46b2f1b29b152348583c6fb20f68f91971617c0d684e0eb163aab6d` |
| `metasploitable-linux-2.0.0.zip` | `2ae8788e95273eee87bd379a250d86ec52f286fa7fe84773a3a8f6524085a1ff` |

[Imagem oficial do Kali](https://www.kali.org/get-kali/#kali-virtual-machines) · [Imagem do Metasploitable 2 publicada pela Rapid7](https://sourceforge.net/projects/metasploitable/files/Metasploitable2/)

Os downloads seguiram redirecionamentos a partir de `https://cdimage.kali.org/kali-2026.3/kali-linux-2026.3-virtualbox-amd64.7z` e `https://downloads.sourceforge.net/project/metasploitable/Metasploitable2/metasploitable-linux-2.0.0.zip`.

3. Criei a VM Metasploitable 2, extraí o ZIP com `tar.exe -xf` para a pasta da VM e anexei o VMDK fornecido. Executei os comandos abaixo no PowerShell, com `$base` definido como a pasta `laboratorio-vbox`, `$vb` apontando para `VBoxManage.exe` e `$disk` contendo o arquivo VMDK extraído.

```powershell
$adaptador = 'VirtualBox Host-Only Ethernet Adapter'
& $vb createvm --name Metasploitable2-Lab --ostype Ubuntu --basefolder $base --register
& $vb modifyvm Metasploitable2-Lab --memory 1024 --cpus 1 --vram 16 --boot1 disk --boot2 none --boot3 none --boot4 none --nic1 hostonly --host-only-adapter1 $adaptador --nictype1 Am79C973 --nic2 none --clipboard-mode disabled --drag-and-drop disabled
& $vb dhcpserver modify --interface $adaptador --vm Metasploitable2-Lab --nic 1 --fixed-address 192.168.56.40 --suppress-opt 3 --suppress-opt 6
& $vb storagectl Metasploitable2-Lab --name IDE --add ide --controller PIIX4
& $vb storageattach Metasploitable2-Lab --storagectl IDE --port 0 --device 0 --type hdd --medium $disk.FullName
& $vb startvm Metasploitable2-Lab --type headless
```

4. Extraí o `.7z` do Kali com `tar.exe -xf` para `Kali-Lab`. O `.vbox` da imagem trazia o UUID de um dos registros inacessíveis. Atribuí um UUID novo e o nome `Kali-Lab` ao elemento `Machine` no XML. Registrei o arquivo, configurei Host-Only antes do primeiro boot, reservei o IP e iniciei a VM.

```powershell
[xml]$xml = Get-Content -LiteralPath $cfg.FullName -Raw
$xml.VirtualBox.Machine.uuid = [guid]::NewGuid().ToString('B')
$xml.VirtualBox.Machine.name = 'Kali-Lab'
$xml.Save($cfg.FullName)
& $vb registervm $cfg.FullName
& $vb modifyvm Kali-Lab --nic1 hostonly --host-only-adapter1 $adaptador --nic2 none --clipboard-mode disabled --drag-and-drop disabled
& $vb dhcpserver modify --interface $adaptador --vm Kali-Lab --nic 1 --fixed-address 192.168.56.30 --suppress-opt 3 --suppress-opt 6
& $vb startvm Kali-Lab --type headless
```

5. Na primeira inicialização, o Kali obteve `192.168.56.101` do DHCP que já estava em execução. Recarreguei o servidor com `VBoxManage dhcpserver restart --interface $adaptador` e renovei a conexão no Kali com `sudo nmcli device disconnect eth0` e `sudo nmcli device connect eth0`. A interface passou para `192.168.56.30/24`.

## Validação

- **Adaptadores.** `VBoxManage showvminfo --machinereadable` confirmou `nic1="hostonly"` e `nic2` a `nic8` como `none` nas duas VMs. Não foi necessário usar NAT temporário.
- **Kali → Metasploitable 2.** `ping -c 3 -W 2 192.168.56.40` recebeu 3 de 3 respostas. `nmap -sn -n 192.168.56.40` confirmou `1 host up`.
- **Metasploitable 2 → Kali.** `ping -c 3 -W 2 192.168.56.30` recebeu 3 de 3 respostas.
- **Rotas.** Nas duas VMs, a única rota IPv4 era `192.168.56.0/24` e a consulta da rota padrão IPv6 não retornou entradas. No Metasploitable 2, `ip route get 1.1.1.1` e `ip -6 route get 2606:4700:4700::1111` indicaram rede inacessível. Essas consultas verificaram a tabela de rotas localmente.
