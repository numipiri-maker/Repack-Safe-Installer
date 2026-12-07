![Repack Safe Installer](assets/repack-safe-installer-banner.png)

# Repack Safe Installer

**Uma ferramenta independente para preparar e acompanhar instalações de software através de instaladores fornecidos pelo utilizador.**

- **Autor:** Nuno Ricardo
- **Idioma:** Português (Portugal) / English
- **Plataforma:** Windows
- **Versão documentada:** BETA5.4 — candidata à publicação
- **Repositório:** [GitHub — Repack Safe Installer](https://github.com/numipiri-maker/Repack-Safe-Installer)

> O Repack Safe Installer não inclui, aloja, fornece nem distribui jogos, instaladores, ficheiros protegidos por direitos de autor, cracks, chaves ou cópias não autorizadas. O utilizador tem de fornecer os seus próprios ficheiros e garantir que tem o direito de os utilizar.

## Índice

- [O que é](#o-que-é)
- [Funcionalidades](#funcionalidades)
- [Capturas de ecrã](#capturas-de-ecrã)
- [Requisitos](#requisitos)
- [Como utilizar](#como-utilizar)
- [O que o programa altera](#o-que-o-programa-altera)
- [Segurança e transparência](#segurança-e-transparência)
- [Testes realizados](#testes-realizados)
- [Limitações conhecidas](#limitações-conhecidas)
- [Licença e marcas de terceiros](#licença-e-marcas-de-terceiros)

## O que é

O Repack Safe Installer é um script Windows em formato `.bat` que utiliza PowerShell para preparar o ambiente, iniciar um instalador que se encontre na mesma pasta do script e acompanhar o processo até este terminar ou ser cancelado.

O projeto nasceu da necessidade de tornar mais controlada a execução de instaladores que podem ser sensíveis a caminhos longos, utilização de recursos do sistema e processos auxiliares de descompressão. O objetivo é automatizar tarefas temporárias e, no final, tentar repor o estado anterior do Windows.

O programa não altera nem substitui o conteúdo do instalador fornecido pelo utilizador.

## Funcionalidades

- Interface bilingue: Português (Portugal) e Inglês.
- Deteção de um executável de instalação na pasta do script.
- Seleção da unidade de destino e utilização de uma pasta `Games`.
- Criação de um caminho curto para a origem através de uma unidade virtual `SUBST`, usando uma letra disponível.
- Pasta temporária `Repack_Temp` na unidade de destino e redirecionamento temporário das variáveis `TEMP` e `TMP`.
- Ajustes temporários de energia do processador durante a instalação: modo Boost desativado e limite máximo de 99%.
- Registo dos valores originais de energia AC/DC e tentativa de reposição com leitura de verificação.
- Exclusões temporárias selecionadas no Microsoft Defender durante o processo.
- Identificação da pasta de instalação efetivamente criada para manter, quando identificada, uma exclusão permanente limitada a essa pasta.
- Monitorização do instalador e de determinados processos auxiliares de descompressão.
- Paragem/reinício do serviço Windows Search de acordo com o estado inicial observado.
- Remoção da unidade virtual e da pasta temporária no final.
- Conclusão automática da janela CMD, sem exigir um clique para retomar a execução.

## Capturas de ecrã

As imagens seguintes mostram a interface, o funcionamento e alguns resultados observados durante os testes do projeto.

### Preparação do ambiente

![Interface de preparação em Português](assets/01-interface-preparacao-pt-blurred.png)

### Repack Safe Installer em funcionamento

![Repack Safe Installer com várias janelas de monitorização](assets/02-four-windows-soft-blur.png)

### Verificação dos ficheiros

![Verificação de 41 ficheiros sem erros CRC](assets/03-verification-41-of-41.png)

### Reposição das definições do processador

![Teste de reposição das definições originais do processador](assets/04-cpu-restore-test.png)

## Requisitos

- Windows 10 ou Windows 11.
- Windows PowerShell disponível no Windows.
- Permissões de administrador: o script solicita elevação UAC quando necessário.
- Instalador `.exe` fornecido pelo próprio utilizador, colocado na mesma pasta do script.
- Espaço livre suficiente na unidade de destino e na unidade de origem.

O comportamento pode variar consoante a versão do Windows, políticas de segurança, antivírus, permissões, tipo de instalador, processos auxiliares e configuração de hardware.

## Como utilizar

1. Descarrega o ficheiro `.bat` a partir da secção **Releases** do GitHub, quando existir uma versão publicada.
2. Coloca o script na mesma pasta do instalador `.exe` que pretendes executar.
3. Executa o script. Se forem necessárias permissões elevadas, aceita o pedido UAC.
4. Escolhe Português ou English.
5. Seleciona a raiz da unidade de destino onde será criada a pasta `Games`.
6. Lê os avisos de espaço disponível e confirma se pretendes continuar.
7. Quando o instalador abrir, utiliza o caminho de destino indicado pelo Repack Safe Installer.
8. Não feches à força a janela do Repack Safe Installer enquanto o instalador ou os processos auxiliares estiverem ativos.
9. Quando o instalador terminar ou for cancelado, aguarda a limpeza automática e a reposição das definições.

A letra da unidade virtual SUBST é escolhida automaticamente entre as letras disponíveis. Pode aparecer no Explorador ou em ferramentas do Windows durante a execução. Não representa um disco físico nem duplica os ficheiros. É removida no fim do processo.

## O que o programa altera

Durante a execução, o programa pode:

- Solicitar privilégios de administrador.
- Criar e remover uma unidade virtual SUBST que aponta para a pasta de origem.
- Criar `Games` e `Repack_Temp` na unidade selecionada.
- Alterar temporariamente `TEMP` e `TMP` no processo e ambiente usados para iniciar o instalador.
- Alterar temporariamente duas definições do plano de energia do processador: `PERFBOOSTMODE` e `PROCTHROTTLEMAX`.
- Adicionar exclusões temporárias ao Microsoft Defender e, se conseguir identificar inequivocamente a pasta real do jogo, manter uma exclusão para essa pasta.
- Parar temporariamente o Windows Search se este estiver em execução e tentar repor o estado inicial.
- Iniciar o instalador e monitorizar processos associados.

No teste documentado, os valores originais do processador eram Boost `2` (Agressivo) e limite máximo `100%`, tanto em AC como em DC. Durante a instalação foram usados Boost `0` e limite `99%`. Estes valores são específicos do ambiente testado; o programa deve guardar e repor os valores encontrados em cada computador, não assumir que são sempre `2` e `100`.

**Importante:** exclusões do Microsoft Defender reduzem a proteção antimalware nas localizações excluídas. A exclusão permanente da pasta do jogo só deve ser mantida quando a pasta real for identificada. O utilizador deve rever as exclusões no Windows Security depois da execução.

O programa não cria um ficheiro de paginação adicional. A configuração de memória virtual existente é preservada.

## Segurança e transparência

O script executa um instalador externo fornecido pelo utilizador com permissões elevadas. Só deve ser utilizado com ficheiros cuja origem e legitimidade o utilizador tenha verificado.

Antes de executar:

- Confirma a origem e a integridade do instalador.
- Revê o código-fonte deste repositório.
- Lê os pedidos de elevação e as alterações propostas.
- Não uses o programa com ficheiros desconhecidos ou suspeitos.
- Mantém cópias de segurança dos dados importantes.

O Repack Safe Installer é fornecido **"tal como está"**, sem garantia de compatibilidade universal ou ausência de erros. O utilizador é responsável pelos ficheiros que executa e pelas decisões de segurança no seu sistema.

## Testes realizados

### Ambiente de teste documentado

| Componente | Ambiente |
|---|---|
| Sistema operativo | Windows 11 |
| Build do Windows | `10.0.26300.10075` |
| Processador | AMD Ryzen 7 5700X |
| Núcleos / threads | 8 / 16 |
| Plano de energia | Desempenho Máximo |
| Memória RAM detetada | 32 GB |
| GPU observada no teste de arranque | NVIDIA GeForce RTX 3070 Ti 8 GB |

### Teste de instalação — BETA5.3

- Destino: unidade `G:` (SSD), pasta `G:\Games`.
- Tempo reportado pelo instalador: **36 minutos e 27 segundos**.
- Verificação: **41/41 ficheiros**, zero erros CRC.
- A pasta real do jogo permaneceu no destino após a limpeza.
- `Repack_Temp` foi removida.
- A unidade virtual SUBST foi removida.
- As exclusões temporárias foram removidas.
- Foi mantida uma exclusão limitada à pasta real identificada do jogo.
- O Windows Search foi iniciado no final.
- As definições de energia do processador foram restauradas e verificadas: Boost `2/2` e limite `100/100%`.
- O jogo foi iniciado até ao menu principal do respetivo software/emulador.

Este teste confirma o resultado naquele computador e com aquele instalador. Não representa um teste de compatibilidade com todos os jogos, instaladores ou configurações.

### Teste de cancelamento e fecho automático — BETA5.4

Foi iniciado o instalador e depois cancelado, sem concluir uma instalação completa. O utilizador observou que o script executou a limpeza e terminou sem ser necessário clicar na janela CMD. Foi também confirmado que o processador regressou aos valores de referência do ambiente: Boost `2/2` e limite `100/100%`.

Este teste valida o percurso de cancelamento observado, não substitui um teste de instalação completa da BETA5.4.

### Teste de interface

A interface foi observada em Português (Portugal) e em Inglês. A seleção de inglês foi verificada visualmente na fase de preparação. Não foi realizado um teste completo de instalação em inglês.

## Limitações conhecidas

- Os testes foram realizados num único computador principal.
- A deteção da pasta de instalação depende da estrutura criada pelo instalador; se não for possível identificar uma única pasta real, o programa não deve criar uma exclusão permanente por suposição.
- Instaladores diferentes podem utilizar processos auxiliares, diretórios ou comportamentos que não foram testados.
- A reposição de serviços e definições do Windows depende das permissões e do estado do sistema.
- O sucesso de um teste não garante que o mesmo resultado ocorra noutro hardware ou versão do Windows.

Relatos de erros e testes em configurações diferentes são bem-vindos através da secção [Issues](https://github.com/numipiri-maker/Repack-Safe-Installer/issues) do GitHub.

## Licença e marcas de terceiros

O código deste projeto é disponibilizado ao abrigo da **Apache License 2.0**. Consulta o ficheiro `LICENSE`.

Repack Safe Installer é um projeto independente, não afiliado, patrocinado ou endossado pela Microsoft, por fabricantes de hardware, por criadores ou editores de jogos, nem por grupos ou serviços de distribuição de terceiros.

Nomes de produtos, jogos, empresas e marcas de terceiros são mencionados apenas para identificação, referência ou descrição. Os respetivos direitos pertencem aos seus titulares.

O projeto não inclui, aloja, fornece ou distribui jogos, instaladores protegidos, conteúdos com direitos de autor, cracks, chaves, ferramentas de contorno de licenças ou cópias não autorizadas. Cabe ao utilizador garantir que possui os direitos necessários para utilizar os ficheiros que fornece ao programa.

---

**Desenvolvido por Nuno Ricardo.**
