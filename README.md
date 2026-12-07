# Repack Safe Installer

**Uma ferramenta para Windows, criada a partir de problemas reais de instalação e desenvolvida através de um processo contínuo de resolução de problemas, testes e aperfeiçoamento.**

O Repack Safe Installer é uma ferramenta independente para Windows, concebida para preparar o ambiente do sistema antes de processos de instalação e descompressão exigentes.

O projeto surgiu após várias falhas de instalação, incluindo erros como `Unarc.dll` e `ISDone.dll`, apesar de terem sido experimentadas diversas soluções habitualmente recomendadas.

## 🚀 Como utilizar

1. Descarrega a versão mais recente do ficheiro `.bat`.
2. Coloca-o na mesma pasta dos ficheiros de instalação.
3. Faz duplo clique no ficheiro `.bat` para iniciar o programa. **Não precisas de o executar manualmente como Administrador.**
4. Se forem necessários privilégios de administrador, o Windows apresenta automaticamente a janela de confirmação do Controlo de Conta de Utilizador (UAC).
5. Seleciona o idioma pretendido: Português ou Inglês.
6. Escolhe a unidade de destino.
7. O programa prepara a estrutura de pastas `Games` e sugere um caminho para a instalação.
8. Introduz o caminho sugerido no instalador, quando solicitado.
9. Aguarda até que a instalação e os componentes adicionais, incluindo o DirectX, estejam concluídos.

## ⚙️ Funcionalidades

- Interface bilingue: Português (Portugal) e Inglês.
- Deteção automática do instalador.
- Verificação do espaço livre na unidade de destino.
- Organização das pastas de destino dentro da pasta `Games`.
- Configuração temporária dos diretórios (`TEMP` e `TMP`).
- Criação de uma unidade virtual temporária através de `SUBST`, para encurtar os caminhos dos ficheiros de origem.
- Preparação do ambiente do sistema para processos exigentes de instalação e descompressão.
- Ajustes temporários das definições de energia do processador.
- Execução do instalador com prioridade de processo elevada.
- Monitorização de determinados processos auxiliares de descompressão.
- Gestão das exclusões do Microsoft Defender.
- Reposição e verificação das definições de energia originais do processador.
- Reposição do estado original do serviço Windows Search.
- Remoção dos diretórios temporários e da unidade virtual após a instalação.
- Fecho automático da janela da Linha de Comandos após a conclusão do processo.

A disponibilidade e o comportamento de algumas funcionalidades podem variar consoante a versão do Windows e a configuração do computador.

## 💽 Unidade virtual temporária (SUBST)

Durante a preparação da instalação, o Repack Safe Installer pode criar uma unidade virtual temporária, identificada por uma letra como `W:` ou outra letra disponível.

Não se trata de um disco físico nem de uma partição real. É um mapeamento temporário criado através da funcionalidade `SUBST` do Windows, que permite aceder à pasta de origem através de um caminho mais curto.

**É normal que esta unidade virtual apareça no Explorador de Ficheiros como uma unidade adicional.**

- Não representa um novo disco físico.
- Não ocupa espaço de armazenamento adicional.
- É utilizada temporariamente para simplificar o acesso aos ficheiros de instalação.
- É removida automaticamente quando o processo termina.

Não removas nem alteres esta unidade virtual enquanto a instalação estiver em curso.

## 🛡️ Microsoft Defender

O programa gere exclusões temporárias para reduzir possíveis interferências durante o processo de instalação.

Após a instalação, as exclusões temporárias são removidas e apenas é mantida a exclusão correspondente à pasta específica de instalação do jogo, quando essa pasta pode ser identificada corretamente.

**Importante:** As exclusões do Microsoft Defender reduzem a proteção em tempo real dos ficheiros e pastas abrangidos. Utiliza esta funcionalidade apenas com ficheiros provenientes de fontes em que confies e verifica regularmente as exclusões configuradas no Windows.

## ⚠️ Informações importantes

- São necessários privilégios de administrador para determinadas operações. Quando necessário, o Windows apresenta automaticamente um pedido de autorização.
- Algumas definições de energia do processador são temporariamente ajustadas, sendo feita uma tentativa de reposição dos valores originais após a instalação.
- A reposição destas definições é verificada antes de o programa terminar.
- As exclusões do Microsoft Defender podem reduzir a proteção contra ameaças de segurança.
- As definições de memória virtual existentes são preservadas; não é criado automaticamente um ficheiro de paginação adicional.
- O comportamento de determinadas funcionalidades pode variar consoante a versão do Windows e a configuração do computador.
- Utiliza apenas ficheiros de instalação provenientes de fontes em que confies.

## 🖥️ Ambiente de testes do autor

O Repack Safe Installer foi desenvolvido e testado no seguinte ambiente:

- **Sistema Operativo:** Windows 11
- **Build do Windows:** `10.0.26300.10075`
- **Processador:** AMD Ryzen 7 5700X
- **Núcleos / Threads:** 8 / 16
- **Plano de energia:** Desempenho Máximo (Ultimate Performance)

Esta configuração corresponde ao ambiente de testes do autor. A compatibilidade com outras configurações de hardware e versões do Windows ainda não foi validada de forma abrangente.

## 🧪 Testes

O projeto foi testado no computador do seu criador, incluindo instalações concluídas com sucesso e verificação da integridade dos ficheiros.

Durante um dos testes, envolvendo *The Legend of Zelda: Ocarina of Time*, a instalação foi concluída em **39 minutos e 16 segundos**, com **41 ficheiros verificados e zero erros**.

Foi também confirmada a reposição das definições de energia do processador, a remoção dos diretórios temporários e a manutenção da exclusão do Microsoft Defender apenas na pasta de instalação do jogo.

Os resultados obtidos numa configuração específica de hardware não garantem o mesmo comportamento noutros computadores.

**Procuramos utilizadores interessados em testar a ferramenta e ajudar a avaliar a sua compatibilidade com diferentes configurações de hardware e versões do Windows.**

Todos os testes e comentários da comunidade são bem-vindos.

## ⚖️ Aviso legal e direitos de terceiros

O **Repack Safe Installer** é uma ferramenta independente para Windows, desenvolvida por Nuno Ricardo.

Este projeto não é afiliado, patrocinado, aprovado ou associado a qualquer criador ou editor de videojogos, grupo de repacks ou fornecedor de software de terceiros.

A ferramenta não inclui, aloja, distribui nem disponibiliza ligações para jogos, ficheiros de instalação protegidos por direitos de autor, cracks, chaves de licença ou cópias não autorizadas de software.

Os utilizadores são responsáveis por garantir que os ficheiros de instalação utilizados foram obtidos legalmente e que a sua utilização respeita a legislação aplicável e os termos de licenciamento do software em causa.

Todos os nomes, marcas registadas e referências a produtos de terceiros pertencem aos respetivos proprietários e são utilizados exclusivamente para fins de identificação, referência ou descrição.

## 📖 História do projeto

Este projeto não começou como uma ideia abstrata. Começou com um problema real.

Depois de inúmeras falhas de instalação, experiências, alterações de configurações e tentativas de resolução sem sucesso, começou a ganhar forma a ideia de desenvolver uma solução própria.

O percurso completo, incluindo os problemas encontrados, as experiências realizadas, as descobertas e os resultados dos testes, está documentado em:

➡️ [HISTORY.md — A história do Repack Safe Installer](HISTORY.md)

## 👨‍💻 Autor

Criado por **Nuno Ricardo**.

Projeto disponibilizado ao abrigo da **Apache License 2.0**.

[English version](README_EN.md) · [História do projeto](HISTORY.md)
