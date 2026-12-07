# Repack Safe Installer

**Uma ferramenta para Windows, criada a partir de problemas reais de instalação e desenvolvida através de um longo processo de investigação, testes e aprendizagem.**

O **Repack Safe Installer** é uma ferramenta bilingue (Português e Inglês), desenvolvida para preparar o ambiente do Windows antes de processos de instalação e descompressão exigentes.

O projeto nasceu depois de sucessivas falhas de instalação associadas a erros como `Unarc.dll` e `ISDone.dll`, mesmo após várias tentativas de resolução através dos métodos habitualmente recomendados.

## 🚀 Como utilizar

1. Descarrega a versão mais recente do ficheiro `.bat`.
2. Coloca-o na mesma pasta onde se encontram os ficheiros de instalação.
3. Faz duplo clique no ficheiro `.bat` para iniciar o programa. **Não é necessário executá-lo manualmente como Administrador.**
4. Se forem necessárias permissões administrativas, o Windows apresentará automaticamente um pedido de confirmação (UAC).
5. Seleciona o idioma pretendido: Português ou Inglês.
6. Escolhe a unidade de destino.
7. O programa prepara a estrutura de pastas `Games` e apresenta um caminho sugerido para a instalação.
8. Introduz o caminho indicado no instalador quando solicitado.
9. Aguarda até que a instalação e os componentes adicionais, incluindo o DirectX, terminem.

## ⚙️ Funcionalidades

- Interface bilingue: Português (Portugal) e Inglês.
- Deteção automática do instalador.
- Verificação do espaço disponível na unidade de destino.
- Organização dos diretórios de destino dentro de `Games`.
- Configuração temporária dos diretórios `TEMP` e `TMP`.
- Criação de uma unidade virtual temporária através de `SUBST`, para encurtar os caminhos dos ficheiros de origem.
- Preparação do ambiente do sistema para instalações e descompressões exigentes.
- Ajuste temporário de parâmetros de energia do processador.
- Execução do instalador com prioridade elevada.
- Acompanhamento de determinados processos auxiliares de descompressão.
- Gestão de exclusões do Microsoft Defender.
- Reposição e verificação das definições originais de energia do processador.
- Recuperação do estado original do serviço Windows Search.
- Remoção dos diretórios temporários e da unidade virtual após a instalação.
- Fecho automático da janela de comando após a conclusão do processo.

A disponibilidade e o comportamento de algumas funcionalidades podem variar consoante a versão do Windows e a configuração do computador.

## 💽 Unidade virtual temporária (SUBST)

Durante a preparação da instalação, o Repack Safe Installer pode criar uma unidade virtual temporária, identificada por uma letra de disco, como `W:` ou outra letra disponível.

Esta unidade não corresponde a um disco físico nem a uma partição real. É um mapeamento temporário criado através da funcionalidade `SUBST` do Windows, que permite aceder à pasta de origem através de um caminho mais curto.

**É normal que esta unidade apareça no Explorador de Ficheiros como se fosse um disco adicional.**

- Não representa um novo disco físico.
- Não ocupa espaço adicional.
- É utilizada temporariamente para facilitar o acesso aos ficheiros de instalação.
- É removida automaticamente no final do processo.

Não elimines nem alteres esta unidade enquanto a instalação estiver em curso.

## 🛡️ Microsoft Defender

O programa gere exclusões temporárias para reduzir possíveis interferências durante o processo de instalação.

Após a conclusão, as exclusões temporárias são removidas e é mantida apenas a exclusão da pasta específica onde o jogo foi instalado, quando esta é identificada corretamente.

**Importante:** uma exclusão do Microsoft Defender reduz a proteção em tempo real sobre os ficheiros abrangidos. Utiliza esta funcionalidade apenas com ficheiros provenientes de fontes em que confias e revê regularmente as exclusões existentes no Windows.

## ⚠️ Informação importante

- São necessárias permissões administrativas para determinadas operações. O pedido de autorização é apresentado automaticamente pelo Windows quando necessário.
- Alguns parâmetros de energia do processador são alterados temporariamente e o programa procura restaurar os valores originais após a instalação.
- A reposição das definições de energia é verificada antes do encerramento do programa.
- As exclusões do Microsoft Defender podem reduzir a proteção contra ameaças.
- As definições de memória virtual existentes são mantidas. Não é criado automaticamente um ficheiro de paginação adicional.
- O comportamento de algumas funcionalidades pode variar consoante a versão do Windows e a configuração do computador.
- Utiliza apenas ficheiros de instalação provenientes de fontes em que confias.

## 🖥️ Ambiente de teste do autor

O Repack Safe Installer foi desenvolvido e testado no seguinte ambiente:

- **Sistema operativo:** Windows 11
- **Compilação do Windows:** `10.0.26300.10075`
- **Processador:** AMD Ryzen 7 5700X
- **Núcleos / Threads:** 8 / 16
- **Plano de energia:** Desempenho Máximo

Esta configuração corresponde ao ambiente de teste do autor. A compatibilidade com outras configurações de hardware e versões do Windows ainda não foi validada de forma abrangente.

## 🧪 Testes

O projeto foi testado no computador do seu autor, incluindo instalações concluídas com sucesso e verificações de integridade dos ficheiros.

Num dos testes realizados com *The Legend of Zelda: Ocarina of Time*, a instalação foi concluída em 39 minutos e 16 segundos, com 41 ficheiros verificados e zero erros.

Foi também confirmada a reposição dos parâmetros de energia do processador, a remoção dos diretórios temporários e a manutenção da exclusão do Microsoft Defender apenas na pasta do jogo.

Os resultados obtidos numa configuração específica não garantem o mesmo comportamento noutros computadores.

**Procuramos utilizadores interessados em testar a ferramenta e ajudar a avaliar a sua compatibilidade com diferentes configurações de hardware e versões do Windows.**

O feedback e os testes de outros utilizadores são bem-vindos.

## ⚖️ Aviso legal e direitos de terceiros

O **Repack Safe Installer** é uma ferramenta independente para Windows, desenvolvida por Nuno Ricardo.

Este projeto não é afiliado, patrocinado, aprovado ou associado a qualquer criador ou distribuidor de jogos, grupo de repacks ou fornecedor de software de terceiros.

A ferramenta não inclui, aloja, distribui nem disponibiliza ligações para jogos, ficheiros de instalação protegidos por direitos de autor, cracks, chaves de licença ou cópias não autorizadas de software.

Os utilizadores são responsáveis por garantir que os ficheiros de instalação utilizados foram obtidos legalmente e que a sua utilização respeita a legislação aplicável e os termos de licenciamento do respetivo software.

Todos os nomes comerciais, marcas registadas e referências a produtos de terceiros pertencem aos respetivos titulares e são utilizados exclusivamente para fins de identificação, referência ou descrição.

## 📖 História do projeto

Este projeto não nasceu de uma ideia abstrata. Nasceu de um problema real.

Depois de inúmeras falhas, experiências, alterações de configurações e tentativas sem sucesso, começou a surgir uma solução própria.

O percurso completo, incluindo os problemas encontrados, as experiências realizadas, as descobertas e os resultados dos testes, está documentado em:

➡️ [STORY.md — A história do Repack Safe Installer](STORY.md)

## 👨‍💻 Autor

Criado por **Nuno Ricardo**.

Projeto disponibilizado ao abrigo da licença **Apache License 2.0**.

[English version](README_EN.md) · [História do projeto](STORY.md)
