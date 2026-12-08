# Repack Safe Installer --- História do Projeto

Este documento regista a evolução do Repack Safe Installer, incluindo as
decisões técnicas, os problemas encontrados durante os testes e as
correções introduzidas.

O objetivo não é apresentar apenas os resultados positivos: os problemas
observados fazem parte do desenvolvimento e ajudam a explicar as
alterações entre versões.

## Origem do projeto

O Repack Safe Installer começou como um script pessoal para preparar e
acompanhar a execução de instaladores no Windows. A ideia foi evoluindo
a partir de testes reais, com atenção especial a caminhos de origem
longos, utilização de recursos do sistema, processos auxiliares de
descompressão e reposição das definições do Windows.

Desde o início, a intenção foi criar uma ferramenta auxiliar: o
utilizador fornece o instalador e escolhe o destino; o script prepara
condições temporárias, acompanha a execução e tenta limpar/restaurar o
sistema no final.

## Primeiras versões e evolução para a interface bilingue

As primeiras iterações estabeleceram a base do fluxo de execução:
localizar o executável, selecionar o destino, preparar diretórios
temporários, iniciar o instalador e acompanhar o seu encerramento.

A evolução seguinte introduziu a interface bilingue em Português
(Portugal) e Inglês, com as mensagens centralizadas num sistema de
tradução. O projeto passou também a distinguir melhor as operações
temporárias e a necessidade de preservar as configurações preexistentes
do Windows.

## BETA3 --- Consolidação do fluxo bilingue

A linha BETA3 desenvolveu a interface bilingue e o fluxo de preparação.
Foram trabalhadas as mensagens de seleção, deteção do instalador,
destino, pasta temporária, exclusões do Microsoft Defender, ajustes do
sistema e conclusão.

A experiência revelou que uma tradução não deve ficar limitada aos
títulos: todas as mensagens de estado, avisos e erros também precisam de
respeitar o idioma selecionado.

## BETA4 --- Preparação do ambiente e acompanhamento

A BETA4 consolidou várias operações de preparação e acompanhamento,
incluindo a utilização de uma unidade virtual SUBST para encurtar o
caminho da pasta de origem, a gestão de diretórios temporários, as
exclusões do Defender e o acompanhamento de processos auxiliares.

Durante os testes foram identificados aspetos a melhorar na passagem de
caminhos com caracteres especiais, na limpeza final e na forma como a
janela CMD terminava o processo.

A unidade SUBST foi mantida por uma razão funcional: permite aceder à
pasta de origem através de um caminho curto, por exemplo `V:\`, em vez
de um caminho longo. É um mapeamento virtual temporário, não um disco
físico nem uma cópia dos ficheiros.

## BETA5 --- Primeiro teste de instalação documentado

A BETA5 preservou os ajustes temporários do processador usados para o
teste: Boost desativado (`PERFBOOSTMODE=0`) e limite máximo de
processador a 99% (`PROCTHROTTLEMAX=99`). O objetivo era reduzir o
comportamento de boost durante a instalação, mantendo a reposição dos
valores originais no final.

Num teste com *The Legend of Zelda: Ocarina of Time*, o instalador
reportou **39 minutos e 16 segundos**. A verificação apresentou **41
ficheiros corretos e zero erros**. O jogo foi iniciado até ao menu
principal do software/emulador utilizado no teste.

A BETA5 confirmou também a remoção da pasta temporária e da unidade
SUBST, bem como a reposição observada das definições do processador e a
gestão das exclusões do Defender.

### Problema identificado

O teste revelou uma diferença entre o nome de pasta sugerido pelo script
e o nome efetivamente criado pelo instalador. Foram observadas duas
pastas com nomes semelhantes: uma vazia e outra com os ficheiros
instalados.

Esta situação mostrou que o script não devia assumir que o instalador
utilizaria exatamente o nome sugerido. A identificação da pasta real
precisava de ser mais robusta.

## BETA5.1 --- Correção da identificação da pasta

A BETA5.1 procurou evitar a criação antecipada da pasta final do jogo e
deixar o instalador criar a sua própria pasta. O objetivo era
identificar a pasta efetivamente criada e limitar a exclusão permanente
do Defender a essa localização.

O teste revelou que a rotina de reposição do processador podia
apresentar uma mensagem de sucesso sem que os valores finais
correspondessem aos valores de referência esperados. A consulta
posterior mostrou Boost `0` e limite máximo `99%`, quando o ambiente de
teste deveria estar em Boost `2` e limite `100%`.

Os valores foram corrigidos manualmente no computador de teste. Este
resultado levou a uma revisão mais rigorosa da captura, reposição e
verificação das definições de energia.

## BETA5.2 --- Reposição verificada e problema de deteção

A BETA5.2 foi preparada para guardar os valores AC/DC do processador,
aplicar os ajustes temporários e voltar a consultar as definições após a
reposição.

O teste de instalação reportou **36 minutos e 18 segundos** e a
verificação apresentou **41/41 ficheiros sem erros**. No entanto, o
script não conseguiu identificar uma única pasta real do jogo e não
criou uma exclusão permanente.

Após a execução, a pasta do jogo não foi encontrada no destino
observado. A causa exata não ficou determinada. A análise do código
disponível não identificou uma instrução explícita destinada a apagar
`Games` ou a pasta do jogo; por isso, o desaparecimento não foi
atribuído conclusivamente à rotina de limpeza.

Este incidente reforçou a necessidade de validar a existência da pasta
final antes de considerar a execução concluída e de nunca permitir que a
limpeza temporária afete o destino da instalação.

## BETA5.3 --- Instalação completa bem-sucedida

A BETA5.3 introduziu a revisão bilingue e melhorias na identificação da
pasta real do jogo, mantendo a unidade SUBST, a limpeza temporária e a
reposição verificada das definições do processador.

### Teste de instalação

-   Unidade de destino: `G:` (SSD).
-   Pasta de destino: `G:\Games`.
-   Tempo reportado pelo instalador: **36 minutos e 27 segundos**.
-   Verificação CRC: **41/41 ficheiros, zero erros**.
-   Pasta real do jogo identificada e preservada após a limpeza.
-   `G:\Repack_Temp` removida.
-   Unidade virtual SUBST removida.
-   Exclusões temporárias do Defender removidas.
-   Exclusão permanente limitada à pasta real identificada do jogo.
-   Windows Search iniciado no final.
-   Definições do processador restauradas e verificadas: Boost `2/2`,
    limite máximo `100/100%`.
-   O jogo foi iniciado até ao menu principal.

Este foi o teste de instalação mais completo documentado no projeto até
esta fase.

### Interface bilingue

A interface foi observada em Português (Portugal) e em Inglês. A fase
inicial em inglês foi verificada visualmente e as mensagens apresentadas
estavam coerentes com o idioma selecionado. Não foi realizada uma
instalação completa em inglês.

## BETA5.4 --- Fecho automático após conclusão ou cancelamento

A BETA5.4 partiu da BETA5.3 e concentrou-se no comportamento da consola
após o instalador terminar ou ser cancelado.

Foi introduzida uma alteração para evitar que a janela CMD ficasse
dependente de um clique para retomar a execução. A configuração
QuickEdit da consola também foi tratada para reduzir a possibilidade de
uma seleção acidental suspender a saída e a contagem decrescente.

### Teste de cancelamento

O instalador foi iniciado e depois cancelado, sem realizar uma segunda
instalação completa. O utilizador observou que a limpeza e a reposição
decorreram sem clicar na janela CMD e que a janela terminou
automaticamente.

Foi confirmado que as definições do processador regressaram aos valores
de referência do ambiente de teste: - Boost: `2` em AC e DC. - Limite
máximo: `100%` em AC e DC.

Este teste valida o percurso de cancelamento observado na BETA5.4. A
instalação completa e o arranque do jogo foram validados na BETA5.3, não
repetidos na BETA5.4.


## BETA5.5 a BETA5.8 --- Desenvolvimento da recuperação

Depois da BETA5.4, o trabalho passou a concentrar-se na proteção contra interrupções inesperadas. Foram experimentadas várias abordagens para guardar o estado temporário da sessão, criar uma tarefa de recuperação no arranque e repor as definições do Windows caso o processo principal deixasse de executar.

Durante esta fase foram encontrados problemas no processo de recuperação e a implementação foi revista. As versões intermédias não devem ser interpretadas como versões finais validadas; a documentação dos resultados confirmados fica associada à BETA5.9.

## BETA5.9 --- Recuperação automática integrada no BAT

A BETA5.9 mantém o fluxo de instalação da linha BETA5.4 e acrescenta uma camada de recuperação. O próprio BAT gera o ficheiro PowerShell de recuperação em `C:\ProgramData\RepackSafeInstaller`, guarda o estado da sessão em `recovery.json` e regista uma tarefa agendada executada como `SYSTEM` no arranque do Windows.

Se o processo principal for interrompido, o mecanismo tenta repor os valores originais do processador, o estado do Windows Search, as exclusões temporárias do Defender, o mapeamento SUBST e a pasta temporária. Se a recuperação não puder ser confirmada, o registo e a tarefa permanecem para nova tentativa e uma nova instalação fica bloqueada enquanto houver recuperação pendente.

### Testes BETA5.9 confirmados pelo utilizador

- Instalação completa concluída com sucesso.
- Interrupção forçada do processo Repack Safe Installer durante uma instalação, mantendo o instalador externo aberto.
- Reinício do Windows após a interrupção.
- Após o arranque, os ajustes temporários do processador já não estavam ativos.
- `recovery.json` já não existia e a tarefa `RepackSafeInstaller-Recovery` tinha sido removida.

Estes resultados foram observados no computador de teste descrito neste documento. Não constituem uma garantia de compatibilidade ou recuperação universal.

## Ambiente de teste documentado

  Componente                           Ambiente
  ------------------------------------ ---------------------------------
  Sistema operativo                    Windows 11
  Build                                `10.0.26300.10075`
  Processador                          AMD Ryzen 7 5700X
  Núcleos / threads                    8 / 16
  RAM detetada                         32 GB
  Plano de energia                     Desempenho Máximo
  GPU observada no teste de arranque   NVIDIA GeForce RTX 3070 Ti 8 GB

## Estado do projeto

A BETA5.9 passou nos testes realizados de instalação completa e de interrupção forçada seguida de reinício, incluindo a reposição observada dos ajustes do processador e a remoção do registo e da tarefa de recuperação.

A BETA5.3 demonstrou uma instalação completa bem-sucedida no computador
de teste, incluindo verificação dos ficheiros, preservação da pasta
final, limpeza e arranque até ao menu principal.

A BETA5.4 demonstrou o percurso de cancelamento com limpeza automática,
fecho da CMD sem clique e reposição das definições do processador.

Estes resultados são promissores, mas foram obtidos num ambiente de
teste limitado. A compatibilidade com outros computadores, versões do
Windows e instaladores ainda precisa de validação comunitária.

## Princípios do projeto

-   Não distribuir nem alojar os instaladores ou conteúdos instalados.
-   Manter o código-fonte disponível para inspeção.
-   Explicar as alterações temporárias efetuadas no Windows.
-   Tentar repor as definições originais e verificar a reposição.
-   Não criar exclusões permanentes do Defender com base em caminhos
    presumidos.
-   Documentar também os problemas, não apenas os sucessos.
-   Não afirmar compatibilidade universal sem testes que a sustentem.

------------------------------------------------------------------------

**Projeto desenvolvido por Nuno Ricardo.**
