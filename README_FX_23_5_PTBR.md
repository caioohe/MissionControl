# MissionControl + DualsenseFX — base 0.16.1 / firmware 23.5.0

Este fork integra o MissionControl oficial v0.16.1 (`47e5d82`) ao driver do
DualsenseFX (`ddd3488`), preservando sua API de efeitos para o Akira.
É um driver experimental para teste: ainda precisa de validação física em um
Switch 1 com firmware 23.5.0 e DualSense.

## O que mudou

- Suporte e patches da firmware 23.5.0 trazidos da v0.16.1.
- Dependências Atmosphere-libs e libnx atualizadas para as revisões dessa release.
- Correções oficiais dos patches Bluetooth para firmwares 22.0.0+.
- Nova leitura normalizada dos gatilhos mantida junto dos valores brutos 0-255
  expostos pelo DualsenseFX. Ambos os formatos de entrada (0x01 e 0x31) adaptados.
- Comandos IPC 6-14 do DualsenseFX mantidos, com tamanhos e ordem dos campos
  usados pelo Akira preservados. Haptics HD continuam experimentais.

## Instalar o pacote compilado

1. Confirme **Atmosphère 1.12.2 ou superior** para a firmware 23.5.0.
2. Desligue o Switch. Faça backup de `atmosphere/contents/010000000000bd00`,
   dos patches do MissionControl e de `config/MissionControl`, se existirem.
3. Extraia o conteúdo da pasta `SD` do pacote na raiz do cartão. É uma
   substituição do MissionControl atual, com o mesmo Title ID; não outro módulo.
4. O pacote contém apenas o MissionControl e seus patches, sem módulo de
   perfis de jogos, overlay ou perfis do Zelda. Sua configuração `.ini` real
   não é substituída: é fornecido somente o modelo `.ini.template`.
5. Reinicie no Atmosphère. Abra **Controles → Mudar ordem ou modo de segurar**.
   Com o DualSense desligado e sem cabo, segure **PS + Create** até a luz piscar.
6. Teste botões e retorno ao menu do Switch antes de abrir o Akira.
7. No Akira com a ponte FX, ative **Settings → Controls → DualSenseFX bridge**
   e mantenha um único controle externo conectado. Comece com LSFG desligado.

Para o primeiro teste dos gatilhos, deixe `dualsense_hd_haptics=false` se usar
esse campo no seu `missioncontrol.ini`. Não é necessário habilitar haptics HD
para receber pressão analógica e efeitos adaptáveis no Akira.

Se ocorrer erro na inicialização, restaure o backup do MissionControl e dos
patches. Não apague toda a pasta Atmosphère nem a configuração do Akira.

## Limites

Esta atualização não adiciona ao Akira a faixa háptica original estéreo do PS5,
o áudio do headset, microfone nem coordenadas do touchpad físico. Não modifica
firmware do controle nem do Switch. O NRO do Akira com a ponte FX não precisa
ser trocado somente por causa desta atualização do driver.

## Construir e verificar

- Inicialize os submódulos nas revisões gravadas no Git.
- Compile a libnx desse checkout e use-a junto do devkitA64 para compilar o
  módulo: `make -C lib/libnx/nx`, depois `make dist` com o SDK correspondente.
- `sh scripts/test_compatibility.sh` executa testes de normalização/ABI no host
  e verifica os comandos IPC e os arquivos críticos contra v0.16.1.
- A compilação do driver não equivale a um teste de boot ou Bluetooth no Switch.

Código original e licenças preservados. O README original descreve o projeto
MissionControl: https://github.com/ndeadly/MissionControl
Recursos FX originais: https://github.com/Melnikoff07/DualsenseFX
