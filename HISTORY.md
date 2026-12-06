# STORY.md
# A história do Repack Safe Installer

## 1. Como tudo começou

O Repack Safe Installer nasceu de um problema real: as dificuldades persistentes durante a instalação de jogos altamente comprimidos no Windows.

As instalações apresentavam frequentemente erros associados aos componentes `Unarc.dll` e `ISDone.dll`. Por vezes, o processo falhava praticamente no início, por volta dos 0,1%. Noutras ocasiões, avançava até aos 5%, 6% ou 8%, podendo chegar um pouco mais longe antes de terminar com um erro.

O comportamento era irregular. A mesma instalação podia falhar em pontos diferentes, sem uma explicação evidente.

Inicialmente, a suspeita recaiu sobre os próprios downloads. Alguns ficheiros foram eliminados e foram experimentadas outras versões dos mesmos jogos.

Os primeiros testes envolveram repacks da FitGirl. Posteriormente, foram também experimentados repacks da DODI. Como os problemas continuavam a surgir em ambas as origens, começou a tornar-se evidente que a causa poderia não estar relacionada exclusivamente com os ficheiros descarregados.

Foi assim que começou uma investigação que acabaria por dar origem ao Repack Safe Installer.

## 2. As primeiras tentativas de resolução

Antes de começar a desenvolver uma ferramenta própria, foram experimentadas várias soluções habitualmente sugeridas para os erros `Unarc.dll` e `ISDone.dll`.

Entre as tentativas realizadas estiveram:

- Copiar e substituir os ficheiros `ISDone.dll` e `Unarc.dll` nas pastas `System32` e `SysWOW64`.
- Instalar diferentes versões dos Microsoft Visual C++ Redistributables.
- Seguir procedimentos apresentados em vídeos e guias de resolução de problemas.
- Consultar as recomendações de resolução de problemas disponibilizadas para repacks da FitGirl.
- Executar os instaladores como administrador.
- Experimentar os modos de compatibilidade do Windows 7 e Windows 8.
- Testar a instalação em Modo de Segurança do Windows.
- Alterar a frequência da memória RAM através da BIOS.
- Modificar as configurações de memória virtual do Windows.
- Experimentar diferentes discos de destino.

Nenhuma destas tentativas resolveu de forma consistente o problema.

### 2.1. Testes em Modo de Segurança

Foi também experimentada a instalação em Modo de Segurança, com o objetivo de reduzir a interferência de serviços e processos do Windows.

Durante este procedimento surgiu uma dificuldade adicional: ao reiniciar, foi necessário introduzir a chave de recuperação do BitLocker para voltar a aceder ao volume protegido.

Mesmo depois de ultrapassada essa situação, os erros de instalação continuaram.

### 2.2. Testes à memória RAM

A memória RAM estava inicialmente configurada para funcionar a 3600 MHz.

Como parte da investigação, a frequência foi reduzida para 2400 MHz, procurando perceber se alguma instabilidade relacionada com a memória poderia estar na origem das falhas.

Os problemas continuaram a ocorrer.

Este teste não permitiu confirmar que a frequência da RAM fosse a causa dos erros.

## 3. A configuração do computador

Os testes iniciais foram realizados num computador com a seguinte configuração:

| Componente | Configuração |
|---|---|
| Processador | AMD Ryzen 7 5700X |
| Núcleos | 8 |
| Memória RAM | 32 GB DDR4 |
| Frequência inicial da RAM | 3600 MHz |
| Unidade C: | SSD M.2 NVMe |
| Unidade G: | SSD |
| Outras unidades | Dois discos HDD |

A unidade C: era utilizada pelo Windows e tinha, na altura dos primeiros testes, aproximadamente 15 GB de espaço livre.

Os instaladores e os ficheiros de destino foram experimentados em diferentes unidades.

Um dos aspetos mais importantes desta investigação foi perceber que mudar o local de instalação não significava necessariamente mudar o local onde o instalador realizava todas as operações temporárias.

## 4. A descoberta do TEMP e do TMP

Um dos momentos decisivos surgiu quando foi analisada a configuração das variáveis de ambiente do Windows.

Mesmo quando os ficheiros de instalação estavam noutra unidade e o jogo seria instalado num disco diferente, as variáveis `TEMP` e `TMP` continuavam a apontar para a localização temporária do Windows, normalmente situada na unidade C:.

Isto significava que os processos de extração podiam continuar a utilizar a unidade C: para operações temporárias, independentemente do destino escolhido para o jogo.

Com apenas cerca de 15 GB livres nessa unidade, esta possibilidade passou a merecer especial atenção.

A hipótese era simples: o instalador poderia precisar de espaço temporário adicional durante a descompressão, mesmo que a unidade escolhida para instalar o jogo tivesse espaço suficiente.

### 4.1. O primeiro teste com uma pasta TEMP alternativa

Foi criada uma pasta temporária noutra unidade, inicialmente através de um teste com uma localização como:

`E:\Temp`

As variáveis `TEMP` e `TMP` foram redirecionadas para essa pasta.

O instalador começou a apresentar um comportamento diferente e conseguiu avançar de forma mais evidente.

Contudo, voltou a ocorrer um erro, desta vez por volta dos 3,4%.

A alteração representou uma pista importante, mas ainda não constituía uma solução definitiva.

### 4.2. A ideia que deu origem à funcionalidade principal

A partir desta descoberta, começou a ganhar forma uma ideia central:

**Se o instalador precisa de espaço temporário durante a descompressão, porque não utilizar uma pasta temporária na própria unidade de destino?**

Desta forma, seria possível evitar que as operações temporárias dependessem exclusivamente do espaço livre existente na unidade do Windows.

Esta passou a ser uma das funcionalidades fundamentais do Repack Safe Installer.

## 5. A investigação sobre o desempenho do processador

Durante os testes foram também observados os comportamentos do processador.

O AMD Ryzen 7 5700X apresentava frequências diferentes consoante as configurações utilizadas e as condições de funcionamento.

Foram experimentadas alterações às opções de gestão de energia do Windows, incluindo:

- `PERFBOOSTMODE`
- `PROCTHROTTLEMAX`

Uma das configurações experimentadas consistia em desativar o modo de Boost através de `PERFBOOSTMODE 0` e limitar o valor máximo de utilização do processador através de `PROCTHROTTLEMAX 99`.

Durante determinados testes, o processador apresentou frequências próximas dos 3,7 GHz.

Esta alteração passou a ser considerada uma possível ajuda à estabilidade durante operações prolongadas de descompressão.

No entanto, não foi possível demonstrar que a limitação do Boost fosse, por si só, a causa da resolução dos problemas.

Por esse motivo, esta funcionalidade deve ser entendida como uma experiência de gestão de desempenho, e não como uma solução universal para erros de instalação.

## 6. A utilização da memória virtual

A memória virtual do Windows também fez parte da investigação.

Foram experimentadas alterações à configuração do ficheiro de paginação, incluindo a possibilidade de utilizar uma unidade diferente da unidade do Windows.

Inicialmente, pareceu existir alguma melhoria com determinadas alterações, mas não foi possível estabelecer uma relação conclusiva entre essas configurações e o sucesso das instalações.

Mais tarde, durante os testes do projeto, surgiram avisos indicando que não tinha sido possível configurar a memória virtual numa determinada unidade.

Nessas situações, o programa continuava a execução sem a configuração adicional pretendida.

É importante distinguir a memória virtual já gerida pelo Windows de uma eventual configuração adicional que o programa tente aplicar.

## 7. A utilização do SUBST

Outra dificuldade identificada estava relacionada com os caminhos de origem demasiado longos.

Quando os instaladores estão guardados em pastas com nomes extensos e vários níveis de diretórios, alguns processos podem encontrar dificuldades relacionadas com o comprimento dos caminhos.

Para reduzir esse problema, foi introduzida a utilização do comando `SUBST`.

Este comando permite associar temporariamente uma letra de unidade a uma pasta existente.

Por exemplo, uma pasta de origem com um caminho extenso pode passar a ser acedida através de uma unidade virtual temporária.

O programa escolhe uma letra disponível, como W:, Y:, V: ou X:, e associa-a à pasta onde se encontra o instalador.

**Esta unidade virtual não corresponde a um disco físico.**

A sua finalidade é apenas encurtar o caminho de acesso aos ficheiros de origem.

A funcionalidade foi mantida porque responde a uma necessidade concreta identificada durante os testes.

## 8. A evolução para uma ferramenta automatizada

Depois de várias experiências manuais, tornou-se evidente que seria mais prático reunir as principais alterações num único programa.

Em vez de alterar manualmente as variáveis de ambiente, criar pastas temporárias, modificar opções de energia e preparar o instalador, o objetivo passou a ser automatizar essas operações.

Foi assim que começou o desenvolvimento do Repack Safe Installer.

A ferramenta foi concebida como um ficheiro Batch (`.bat`), recorrendo também ao PowerShell para executar operações que não seriam tão simples de implementar apenas com comandos tradicionais do CMD.

A escolha do formato `.bat` foi intencional.

O projeto não pretende esconder o seu funcionamento através de um executável compilado. O código deve continuar acessível, editável e compreensível.

## 9. As principais funcionalidades desenvolvidas

Ao longo das versões, o programa passou a reunir várias operações de preparação do Windows.

### 9.1. Elevação de privilégios

Algumas das operações necessárias exigem privilégios de administrador.

O programa utiliza o mecanismo UAC do Windows para solicitar a elevação quando necessário.

### 9.2. Identificação do instalador

O programa analisa os ficheiros executáveis existentes na pasta de origem.

Procura identificar o instalador principal, dando prioridade a um ficheiro com o nome `setup.exe` e recorrendo a critérios adicionais quando necessário.

São excluídos alguns executáveis auxiliares, como verificadores de ficheiros, desinstaladores e instaladores de componentes adicionais.

A seleção automática é uma funcionalidade de conveniência, mas não garante que o executável escolhido seja sempre o correto em todos os repacks.

### 9.3. Seleção da pasta de destino

É apresentada uma janela para selecionar a localização onde o jogo será instalado.

A unidade escolhida passa também a ser considerada para a criação da pasta temporária.

### 9.4. Redirecionamento de TEMP e TMP

O programa prepara uma pasta temporária na unidade de destino.

A localização utilizada nas versões testadas inclui:

`G:\Repack_Temp`

As variáveis `TEMP` e `TMP` são direcionadas para essa localização durante a execução.

Esta funcionalidade procura reduzir a dependência do espaço livre existente na unidade C:.

### 9.5. Verificação do espaço disponível

O programa calcula uma estimativa do espaço necessário com base no tamanho dos ficheiros de origem.

Foi utilizada uma margem de referência de aproximadamente 2,2 vezes o tamanho da pasta de origem.

Este valor é uma estimativa operacional e não uma garantia de espaço suficiente para todos os instaladores.

### 9.6. Prioridade do processo

O instalador principal é executado com prioridade elevada.

O objetivo é dar maior prioridade aos processos associados à instalação, embora isso possa afetar a capacidade de resposta do computador durante operações exigentes.

### 9.7. Preparação do Windows Search

O serviço `WSearch`, associado à indexação de pesquisa do Windows, é temporariamente interrompido durante a instalação.

No final, o programa procura repor o estado de funcionamento do serviço.

### 9.8. Exclusões do Microsoft Defender

Durante o desenvolvimento foi introduzida a possibilidade de adicionar exclusões ao Microsoft Defender para determinadas localizações utilizadas durante a instalação.

As localizações consideradas incluem:

- Pasta de origem.
- Caminho virtual criado através do SUBST.
- Pasta temporária.
- Unidade de destino.

A exclusão da unidade de destino é particularmente abrangente.

Significa que a proteção em tempo real do Defender pode deixar de analisar os ficheiros dessa unidade, pelo que esta opção tem implicações de segurança importantes.

Nas versões analisadas, a exclusão da unidade de destino não era removida automaticamente durante a limpeza final, ao contrário de algumas das outras exclusões.

Esta decisão e o respetivo comportamento devem ser claramente documentados e avaliados antes de qualquer utilização.

## 10. Os primeiros resultados relevantes

Um dos momentos importantes do desenvolvimento aconteceu durante os testes com Red Dead Redemption.

Depois de várias tentativas e alterações ao programa, foi possível realizar uma instalação bem-sucedida.

O processo demorou perto de duas horas.

Este resultado foi especialmente relevante porque demonstrou que a abordagem estava a produzir resultados positivos no computador utilizado para os testes.

Não foi, contudo, possível concluir que todas as alterações introduzidas fossem individualmente responsáveis pelo sucesso.

O resultado serviu como uma confirmação prática de que valia a pena continuar a desenvolver o projeto.

## 11. A evolução da interface e da experiência de utilização

Com o aumento das funcionalidades, tornou-se necessário melhorar a apresentação das mensagens e a interação com o utilizador.

O objetivo passou a ser tornar mais claro o que o programa estava a fazer em cada fase.

Entre os elementos que precisavam de explicação estavam:

- A seleção da pasta de origem.
- A seleção da pasta de destino.
- A criação da pasta temporária.
- A utilização de uma unidade virtual SUBST.
- A preparação das configurações do Windows.
- A execução do instalador.
- A reposição das configurações no final.

A utilização de letras de unidade virtuais, por exemplo, podia gerar dúvidas quando o utilizador via uma nova unidade aparecer no Explorador do Windows.

Por isso, tornou-se importante explicar que se tratava apenas de um caminho virtual temporário e não de uma nova unidade física.

O projeto evoluiu também no sentido de apresentar mensagens em português e inglês, permitindo que a ferramenta fosse compreendida por utilizadores de diferentes países.

## 12. A publicação no GitHub

Com o projeto mais desenvolvido, surgiu a necessidade de o organizar e disponibilizar publicamente.

Foi criado o repositório:

https://github.com/numipiri-maker/Repack-Safe-Installer

A publicação no GitHub permite:

- Disponibilizar o código-fonte.
- Manter o histórico de desenvolvimento.
- Documentar as funcionalidades.
- Registar alterações e melhorias.
- Permitir que outras pessoas analisem o funcionamento do programa.
- Receber sugestões e contributos.

A documentação foi organizada para incluir uma apresentação do projeto em português e uma versão em inglês.

A intenção é manter o projeto acessível e transparente, preservando a identificação do autor original.

## 13. A licença do projeto

O repositório utiliza a licença Apache License 2.0.

Esta licença permite a utilização, modificação, distribuição e utilização comercial do código, desde que sejam respeitadas as condições da licença.

Entre outras condições, devem ser preservados os avisos de direitos de autor e de licença aplicáveis.

As alterações realizadas por terceiros devem ser identificadas de forma adequada.

O objetivo é permitir que o projeto possa ser utilizado e melhorado por outras pessoas sem perder a referência à sua origem.

## 14. A evolução para a versão BETA3

Com a evolução do projeto, foi criada uma versão bilingue identificada como BETA3.

Esta versão representou mais uma etapa na organização do programa e na melhoria da experiência de utilização.

A interface passou a contemplar mensagens em português e inglês, mantendo a estrutura de execução baseada em Batch e PowerShell.

Os testes continuaram a centrar-se na preparação do ambiente Windows, no redirecionamento das pastas temporárias, na gestão de processos e na execução dos instaladores.

A versão BETA3 serviu também de base para identificar aspetos que precisavam de ser melhorados.

## 15. O teste com The Legend of Zelda: Ocarina of Time

A 6 de dezembro de 2026 foi realizado um novo teste relevante, desta vez com uma instalação de The Legend of Zelda: Ocarina of Time.

O destino escolhido foi:

`G:\Legend of Zelda - Ocarina of Time`

A pasta temporária utilizada foi:

`G:\Repack_Temp`

Durante o teste, o programa apresentou um aviso relacionado com a impossibilidade de configurar a memória virtual adicional na unidade escolhida.

A execução prosseguiu sem essa configuração.

### 15.1. Resultado da instalação

A instalação foi concluída em:

**39 minutos e 10 segundos.**

No ecrã de verificação foram apresentados os seguintes resultados:

| Verificação | Resultado |
|---|---:|
| Ficheiros verificados | 41 |
| Ficheiros corretos | 41 |
| Erros encontrados | 0 |

O resultado foi particularmente positivo: todos os 41 ficheiros apresentados na verificação foram considerados corretos.

### 15.2. Instalação do DirectX

Após a verificação, foi executada a etapa de instalação do DirectX.

O instalador terminou indicando que já existia uma versão igual ou mais recente instalada no sistema.

Esta etapa terminou sem necessidade de substituir a versão existente.

### 15.3. Arranque do jogo

Depois da instalação, o jogo foi aberto através do emulador Fritchii v6.5.

Foi possível chegar ao menu principal.

Posteriormente, começou a preparação de shaders, uma operação própria do funcionamento do emulador.

A preparação dos shaders não faz parte da instalação do repack e não deve ser confundida com a verificação dos ficheiros instalados.

O teste não incluiu ainda uma validação completa da jogabilidade, configuração dos controlos ou uma sessão prolongada de jogo.

Por isso, o resultado deve ser descrito com precisão: a instalação foi concluída, os ficheiros foram verificados sem erros e o jogo chegou ao menu principal do emulador.

## 16. Observações sobre o desempenho no teste de Zelda

Durante o teste foram observadas alterações na frequência de funcionamento do processador.

Durante a instalação, foram registados valores próximos dos 3,38 GHz.

Depois da conclusão do processo e da reposição das configurações de energia, foi observado um valor próximo dos 4,39 GHz.

Esta diferença é coerente com a alteração temporária das opções de desempenho utilizadas pelo programa.

No entanto, os valores observados dependem das condições de funcionamento do computador e não representam frequências fixas ou garantidas.

## 17. A evolução para o BETA4

Depois dos testes realizados com a versão anterior, foram identificadas várias melhorias importantes.

A versão BETA4 foi preparada como uma tentativa de tornar a execução e a limpeza final mais cuidadosas.

Entre as alterações introduzidas estão:

### 17.1. Preservação das configurações de energia

Em vez de assumir valores fixos para repor as opções do processador, a nova abordagem procura guardar os valores existentes antes da execução.

No final, tenta recuperar as configurações anteriores.

Esta alteração procura evitar que o programa deixe o computador com opções de energia diferentes das que estavam configuradas originalmente.

### 17.2. Estado original do Windows Search

A nova abordagem procura identificar se o serviço Windows Search estava em execução antes de iniciar a instalação.

O objetivo é evitar iniciar um serviço que já se encontrava parado antes da utilização do programa.

### 17.3. Monitorização de processos auxiliares

Foi introduzida uma tentativa de acompanhar processos auxiliares utilizados por determinados métodos de descompressão.

Entre os nomes considerados encontram-se:

- `cls-magic2`
- `cls-srep`
- `cls-lolz`

A intenção é evitar que a ferramenta considere a instalação completamente terminada enquanto ainda existem processos auxiliares relevantes em execução.

Esta funcionalidade necessita de validação prática adicional, uma vez que o acompanhamento de processos descendentes pode ser complexo quando os instaladores criam e terminam vários processos.

### 17.4. Preservação da pasta temporária

Uma alteração importante foi a decisão de deixar de eliminar automaticamente a pasta:

`Repack_Temp`

A pasta passa a ser preservada depois da instalação.

Esta decisão permite analisar os ficheiros e diretórios temporários deixados pelo processo, facilitando futuras investigações e diagnósticos.

Durante os testes foram observadas subpastas temporárias com nomes semelhantes a:

- `is-IMCBB.tmp`
- `is-MQJVC.tmp`

Estes diretórios foram identificados dentro da pasta `Repack_Temp`.

É importante não confundir estes diretórios temporários com os ficheiros de dados que podem permanecer na pasta de instalação do próprio jogo.

### 17.5. Fecho automático da janela

Foi também preparada uma alteração ao comportamento da janela final.

A intenção é permitir que a janela se feche automaticamente após um período de espera, mantendo a possibilidade de o utilizador carregar numa tecla para a fechar imediatamente.

### 17.6. Configuração da memória virtual

Nesta versão foi abandonada a tentativa de criar uma configuração adicional de memória virtual na unidade de destino.

A abordagem passa por manter a configuração de memória virtual já existente no Windows.

Esta alteração procura evitar operações adicionais que possam falhar ou exigir reinicializações desnecessárias.

## 18. Limitações e aspetos ainda por validar

Apesar dos resultados positivos, o projeto continua em desenvolvimento.

É importante distinguir funcionalidades implementadas, resultados efetivamente observados e hipóteses que ainda precisam de testes.

Entre os aspetos que exigem atenção encontram-se:

- A seleção automática do executável correto em diferentes tipos de repack.
- A monitorização dos processos auxiliares de descompressão.
- A recuperação das configurações do Windows caso a execução seja interrompida inesperadamente.
- A gestão correta das exclusões do Microsoft Defender.
- A validação do comportamento da pasta temporária em diferentes instaladores.
- A confirmação do comportamento em computadores com configurações de hardware diferentes.
- A avaliação dos efeitos da prioridade elevada sobre a utilização normal do computador.

A versão BETA4 foi preparada e gerada, mas não deve ser considerada plenamente validada apenas por ter sido criada.

É necessária uma execução real em Windows e a realização de testes adicionais.

## 19. O que este projeto pretende resolver

O Repack Safe Installer não pretende corrigir todos os erros `Unarc.dll` ou `ISDone.dll`.

Estes erros podem ter diferentes origens, incluindo problemas nos ficheiros, memória, armazenamento, permissões, configurações do sistema ou outros fatores.

A proposta do projeto é mais específica:

**Preparar temporariamente o ambiente Windows para tentar tornar determinadas instalações de repacks mais estáveis.**

O projeto procura automatizar operações que, de outra forma, teriam de ser realizadas manualmente e que nem sempre são evidentes para o utilizador.

A descoberta de que as pastas TEMP e TMP podem continuar a utilizar a unidade do Windows, mesmo quando o destino da instalação é outro disco, foi uma das principais motivações para o desenvolvimento desta ferramenta.

## 20. Uma ferramenta criada a partir de um problema real

O Repack Safe Installer não nasceu de um exercício teórico nem de uma ideia abstrata.

Nasceu de várias tentativas falhadas, de pesquisas, de testes, de alterações à configuração do Windows e da necessidade de encontrar uma abordagem prática para um problema concreto.

O projeto evoluiu gradualmente:

1. Identificação dos erros durante as instalações.
2. Experimentação de soluções convencionais.
3. Testes com diferentes repacks.
4. Testes com diferentes unidades de armazenamento.
5. Investigação das variáveis TEMP e TMP.
6. Redirecionamento das operações temporárias.
7. Automatização das configurações do Windows.
8. Introdução do SUBST para encurtar caminhos.
9. Integração de funcionalidades de gestão de processos e serviços.
10. Criação de uma interface bilingue.
11. Publicação do projeto no GitHub.
12. Continuação dos testes e desenvolvimento das versões BETA.

Cada tentativa contribuiu para compreender melhor o comportamento dos instaladores e para identificar melhorias possíveis.

Nem todas as experiências produziram resultados positivos. Algumas não tiveram qualquer efeito, outras produziram melhorias temporárias e algumas levantaram novas questões.

Essas tentativas fazem parte da história do projeto e são tão importantes para a sua documentação como os testes bem-sucedidos.

## 21. Estado do projeto

O Repack Safe Installer encontra-se em desenvolvimento e em fase de testes.

Os resultados já observados incluem:

- Instalação bem-sucedida de Red Dead Redemption, num processo que demorou perto de duas horas.
- Instalação de The Legend of Zelda: Ocarina of Time concluída em 39 minutos e 10 segundos.
- Verificação de 41 ficheiros sem erros no teste de Zelda.
- Acesso ao menu principal do jogo através do emulador Fritchii v6.5.
- Identificação de melhorias possíveis na reposição das configurações do Windows.
- Introdução de uma abordagem de preservação dos ficheiros temporários para facilitar diagnósticos.

Estes resultados foram obtidos num ambiente de teste específico e não constituem uma garantia de funcionamento em todos os computadores ou com todos os repacks.

## 22. Autor e agradecimentos

**Autor:** Nuno Ricardo

**Projeto:** Repack Safe Installer

**Repositório:** https://github.com/numipiri-maker/Repack-Safe-Installer

O projeto foi desenvolvido a partir de uma necessidade pessoal, através de investigação, experimentação e desenvolvimento próprio.

A documentação pretende preservar não apenas o resultado final, mas também o percurso que levou à sua criação.

A intenção é disponibilizar uma ferramenta transparente, cujo funcionamento possa ser analisado, compreendido e melhorado pela comunidade.

---

*Documento de acompanhamento da história e evolução do Repack Safe Installer. O conteúdo deverá ser atualizado à medida que forem realizados novos testes, corrigidos problemas e desenvolvidas novas versões.*
