![Repack Safe Installer](assets/repack-safe-installer-banner.png)

# Repack Safe Installer

**Ferramenta independente para preparar, iniciar e acompanhar instaladores fornecidos pelo utilizador no Windows.**

- **Autor:** Nuno Ricardo
- **Idiomas:** Português (Portugal) / English
- **Plataforma:** Windows 10 / Windows 11 (testes documentados em Windows 11)
- **Versão:** BETA5.9
- **Repositório:** https://github.com/numipiri-maker/Repack-Safe-Installer

> O Repack Safe Installer não inclui, aloja, fornece nem distribui jogos, instaladores, ficheiros protegidos por direitos de autor, cracks, chaves ou cópias não autorizadas. O utilizador fornece os seus próprios ficheiros e é responsável por garantir que tem o direito de os utilizar.

## Índice

- [O que é](#o-que-é)
- [Funcionalidades](#funcionalidades)
- [Proteção e recuperação automática](#proteção-e-recuperação-automática)
- [Capturas de ecrã](#capturas-de-ecrã)
- [Requisitos](#requisitos)
- [Como utilizar](#como-utilizar)
- [O que o programa altera](#o-que-o-programa-altera)
- [Segurança e transparência](#segurança-e-transparência)
- [Testes realizados](#testes-realizados)
- [Limitações conhecidas](#limitações-conhecidas)
- [Licença e marcas de terceiros](#licença-e-marcas-de-terceiros)

## O que é

O Repack Safe Installer é um script Windows em formato `.bat` que utiliza PowerShell para preparar o ambiente, iniciar um instalador executável colocado na mesma pasta e acompanhar o instalador e processos auxiliares relevantes.

O projeto procura tornar mais controlada a execução de instalações demoradas ou sensíveis a caminhos longos, utilização de recursos do sistema e processos auxiliares de descompressão. O programa não altera nem substitui o conteúdo do instalador fornecido pelo utilizador.

## Funcionalidades

- Interface bilingue: Português (Portugal) e Inglês.
- Deteção automática do instalador na pasta do script.
- Seleção da unidade e pasta de destino, com sugestão de `Games`.
- Caminho curto para a origem através de uma unidade virtual `SUBST`.
- Pasta temporária `Repack_Temp` na unidade de destino e redirecionamento temporário de `TEMP` e `TMP`.
- Ajustes temporários de energia do processador durante a instalação: Boost desativado (`PERFBOOSTMODE=0`) e limite máximo a 99% (`PROCTHROTTLEMAX=99`), com captura e reposição dos valores originais AC/DC.
- Exclusões temporárias selecionadas no Microsoft Defender; quando a pasta real de instalação é identificada, pode ser mantida uma exclusão limitada a essa pasta.
- Gestão do serviço Windows Search de acordo com o estado inicial observado.
- Monitorização do instalador e de processos auxiliares de descompressão.
- Limpeza final, reposição das definições e verificação dos valores restaurados.
- **Recuperação automática após interrupção inesperada ou reinício do Windows**, através de um motor PowerShell gerado pelo próprio BAT e de uma tarefa agendada de arranque.

## Proteção e recuperação automática

A BETA5.9 inclui uma camada de recuperação destinada a reduzir o risco de deixar alterações temporárias ativas se o processo principal for terminado inesperadamente ou se o Windows reiniciar durante uma instalação.

O próprio BAT cria a pasta de suporte em `C:\ProgramData\RepackSafeInstaller`, gera o motor `Recover-RepackSafeInstaller.ps1`, regista o estado necessário no ficheiro `recovery.json` e cria uma tarefa agendada executada como `SYSTEM` no arranque do Windows.

Quando existe uma sessão pendente, o mecanismo tenta:

- Restaurar os valores originais de Boost e do limite máximo do processador em AC/DC.
- Repor o estado do Windows Search, quando o serviço foi parado por esta execução.
- Remover apenas as exclusões temporárias do Defender registadas como adicionadas por esta execução.
- Remover o mapeamento SUBST criado pela sessão.
- Remover a pasta temporária exclusiva dessa sessão.
- Manter o registo e a tarefa de recuperação se alguma etapa não puder ser confirmada; a nova instalação fica bloqueada enquanto a recuperação pendente não for resolvida.

A recuperação é uma tentativa automatizada e depende das permissões, serviços e componentes de segurança disponíveis no Windows. Não constitui uma garantia universal de recuperação em qualquer circunstância.

## Capturas de ecrã

### Preparação do ambiente

![Interface de preparação em Português](assets/01-interface-preparacao-pt-blurred.png)

### Repack Safe Installer em funcionamento

![Repack Safe Installer em funcionamento](assets/02-four-windows-soft-blur.webp)

### Verificação dos ficheiros

![Verificação de 41 ficheiros sem erros](assets/03-verification-41-of-41.png)

### Reposição das definições do processador

![Teste de reposição das definições originais do processador](assets/04-cpu-restore-test.webp)

## Requisitos

- Windows 10 ou Windows 11; os testes descritos foram realizados em Windows 11.
- Windows PowerShell 5.1.
- Permissões de administrador. O script necessita de elevação para algumas operações do sistema e para criar a tarefa agendada de recuperação.
- Instalador `.exe` fornecido pelo utilizador, colocado na mesma pasta do BAT.
- Espaço livre suficiente na unidade de origem e na unidade de destino.

O comportamento pode variar consoante a versão do Windows, políticas de segurança, antivírus, permissões, tipo de instalador, processos auxiliares e hardware.

## Como utilizar

1. Descarrega `Repack-Safe-Installer-BETA5.9.bat`.
2. Coloca o BAT na mesma pasta do instalador `.exe` que pretendes executar.
3. Executa o BAT e aceita o pedido UAC, se apresentado.
4. Escolhe Português ou English.
5. Seleciona a unidade de destino e confirma o espaço disponível.
6. Segue o caminho de destino indicado pelo Repack Safe Installer no instalador externo.
7. Evita terminar à força o Repack Safe Installer enquanto o instalador e os processos auxiliares estiverem ativos. Se ocorrer uma interrupção inesperada, a proteção de recuperação fica preparada para atuar no arranque seguinte.
8. Quando a instalação terminar ou for cancelada, aguarda a limpeza e a reposição automáticas.

A letra da unidade SUBST é escolhida entre as disponíveis. É um mapeamento virtual temporário, não um disco físico nem uma cópia dos ficheiros.

## O que o programa altera

Durante a execução, o programa pode:

- Solicitar privilégios de administrador.
- Criar e remover uma unidade virtual SUBST que aponta para a pasta de origem.
- Criar `Games` e uma pasta `Repack_Temp` exclusiva na unidade selecionada.
- Alterar temporariamente `TEMP` e `TMP` no ambiente usado para iniciar o instalador.
- Alterar temporariamente `PERFBOOSTMODE` e `PROCTHROTTLEMAX` no plano de energia ativo.
- Adicionar exclusões temporárias ao Microsoft Defender e, quando identificada inequivocamente, manter uma exclusão para a pasta real de instalação.
- Parar temporariamente o Windows Search se estiver ativo e tiver de ser parado por esta execução.
- Criar `C:\ProgramData\RepackSafeInstaller`, gerar o script PowerShell de recuperação, guardar o estado da sessão e registar uma tarefa agendada durante a instalação.

No ambiente de teste, os valores originais eram Boost `2` e limite máximo `100%` em AC/DC. Durante a instalação foram usados Boost `0` e limite `99%`. Estes valores são específicos do teste; o programa guarda os valores encontrados no computador em utilização.

**Importante:** exclusões do Microsoft Defender reduzem a proteção antimalware nas localizações excluídas. O utilizador deve rever as exclusões no Windows Security depois da execução. A exclusão permanente da pasta de instalação só deve ser mantida quando a pasta real for identificada.

O programa preserva a configuração de memória virtual existente e não cria um ficheiro de paginação adicional.

## Segurança e transparência

O script inicia um instalador externo fornecido pelo utilizador e pode fazê-lo com permissões elevadas. Utiliza apenas ficheiros cuja origem e legitimidade tenhas verificado.

Antes de executar:

- Confirma a origem e a integridade do instalador.
- Revê o código-fonte deste repositório.
- Lê os pedidos UAC e as alterações propostas.
- Não utilizes ficheiros desconhecidos ou suspeitos.
- Mantém cópias de segurança dos dados importantes.

O projeto é fornecido **"tal como está"**, sem garantia de compatibilidade universal ou ausência de erros. O utilizador é responsável pelos ficheiros que executa e pelas decisões de segurança no seu sistema.

## Testes realizados

### Ambiente principal de teste

| Componente | Ambiente |
|---|---|
| Sistema operativo | Windows 11 |
| Build observada | `10.0.26300.10075` |
| Processador | AMD Ryzen 7 5700X |
| Núcleos / threads | 8 / 16 |
| RAM detetada | 32 GB |
| Plano de energia | Desempenho Máximo |
| GPU observada | NVIDIA GeForce RTX 3070 Ti 8 GB |

### Instalação completa e verificação de ficheiros

Num teste anterior documentado, o instalador reportou 36 minutos e 27 segundos. A verificação apresentou 41/41 ficheiros e zero erros CRC. A pasta real de instalação permaneceu no destino, a pasta temporária e a unidade SUBST foram removidas, as exclusões temporárias foram limpas, o Windows Search foi iniciado e os valores do processador foram restaurados e verificados. O jogo foi iniciado até ao menu principal.

### BETA5.9 — instalação completa

O utilizador confirmou que a instalação completa com a BETA5.9 terminou com sucesso nos testes realizados.

### BETA5.9 — interrupção forçada e recuperação após reinício

Foi realizado um teste em que o processo do Repack Safe Installer foi terminado durante a instalação, mantendo o instalador externo do jogo aberto. Depois de reiniciar o Windows, o utilizador confirmou que o processador já não estava sujeito aos ajustes temporários. Foram também confirmados os seguintes resultados:

- `recovery.json` já não existia.
- A tarefa agendada `RepackSafeInstaller-Recovery` já não existia.
- Os valores de energia do processador tinham regressado aos valores originais observados.

Este teste confirma o comportamento observado nesse computador. Não garante recuperação em todos os sistemas ou perante qualquer tipo de falha.

## Limitações conhecidas

- Os testes foram realizados num computador principal; são necessários testes comunitários em hardware e configurações diferentes.
- A deteção da pasta de instalação depende da estrutura criada pelo instalador.
- Instaladores diferentes podem utilizar processos auxiliares e comportamentos não testados.
- A recuperação depende da execução correta da tarefa agendada, das permissões do Windows e da disponibilidade dos componentes necessários.
- Uma exclusão do Defender pode não ser removida se o Microsoft Defender ou os respetivos cmdlets estiverem indisponíveis ou bloqueados por políticas.
- Um teste bem-sucedido não garante o mesmo resultado noutro computador.

Relatos de erros e testes adicionais são bem-vindos em [GitHub Issues](https://github.com/numipiri-maker/Repack-Safe-Installer/issues).

## Licença e marcas de terceiros

O projeto é disponibilizado ao abrigo da **Apache License 2.0**. Consulta o ficheiro `LICENSE`.

Repack Safe Installer é um projeto independente, não afiliado, patrocinado ou endossado pela Microsoft, por fabricantes de hardware, por criadores ou editores de jogos, nem por grupos ou serviços de distribuição de terceiros.

Nomes de produtos, jogos, empresas e marcas são utilizados apenas para identificação ou referência. Os respetivos direitos pertencem aos seus titulares.

---

**Desenvolvido por Nuno Ricardo.**
