# Repack Safe Installer

**Uma ferramenta para Windows, criada a partir de problemas reais de instalação e desenvolvida através de um longo processo de investigação, testes e aprendizagem.**

O **Repack Safe Installer** é uma ferramenta bilingue (Português e Inglês), desenvolvida para preparar o ambiente do Windows antes de processos de instalação e descompressão exigentes.

O projeto nasceu depois de sucessivas falhas de instalação associadas a erros como `Unarc.dll` e `ISDone.dll`, mesmo após várias tentativas de resolução através dos métodos habitualmente recomendados.

## 🚀 Como utilizar

1. Descarrega a versão mais recente do ficheiro `.bat`.
2. Coloca-o na pasta onde se encontram os ficheiros de instalação.
3. Executa-o como Administrador.
4. Seleciona o idioma pretendido.
5. Escolhe a unidade e a pasta de destino.
6. Segue as instruções apresentadas no ecrã.

## ⚙️ Funcionalidades

- Deteção automática do instalador.
- Configuração de diretórios temporários (`TEMP` e `TMP`).
- Criação de uma unidade virtual temporária através de `SUBST`, para encurtar o caminho dos ficheiros de origem.
- Preparação do ambiente do sistema para a instalação.
- Configuração temporária de parâmetros de energia do processador.
- Execução do instalador com prioridade elevada.
- Gestão de exclusões do Microsoft Defender.
- Acompanhamento de determinados processos auxiliares de descompressão.
- Recuperação de algumas configurações após a instalação.

A disponibilidade e o comportamento de algumas funcionalidades podem variar consoante a versão do Windows e a configuração do computador.

## ⚠️ Informação importante

- Requer permissões de Administrador.
- Altera temporariamente determinadas configurações do Windows.
- As exclusões do Microsoft Defender podem reduzir a proteção contra ameaças. Revê sempre as exclusões aplicadas.
- A configuração adicional de memória virtual não é garantida em todas as unidades.
- Os ficheiros temporários podem ser mantidos para diagnóstico.
- Utiliza apenas ficheiros de instalação provenientes de fontes em que confias.

## 🧪 Testes

O projeto foi testado no computador do seu autor, incluindo instalações concluídas com sucesso e verificações de integridade dos ficheiros.

Os resultados obtidos numa configuração específica não garantem o mesmo comportamento noutros computadores.

O feedback e os testes de outros utilizadores são bem-vindos.

## 📖 História do projeto

Este projeto não nasceu de uma ideia abstrata. Nasceu de um problema real.

Depois de inúmeras falhas, experiências, alterações de configurações e tentativas sem sucesso, começou a surgir uma solução própria.

O percurso completo, incluindo os problemas encontrados, as experiências realizadas, as descobertas e os resultados dos testes, está documentado em:

➡️ [HISTORY.md — A história do Repack Safe Installer](HISTORY.md)

## 👨‍💻 Autor

Criado por **Nuno Ricardo**.

Projeto disponibilizado ao abrigo da licença **Apache License 2.0**.

[English version](README_EN.md) · [História do projeto](HISTORY.md)
