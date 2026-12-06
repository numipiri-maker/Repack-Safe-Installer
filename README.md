# 🇵🇹 Repack Safe Installer

**Uma ferramenta para Windows, desenvolvida por Nuno Ricardo.**

O Repack Safe Installer nasceu de um problema real: falhas sucessivas durante instalações de software altamente comprimido, acompanhadas por erros como `Unarc.dll` e `ISDone.dll`.

Depois de várias tentativas, experiências e testes com diferentes configurações do Windows, foi encontrada uma abordagem que resolveu o problema no ambiente do próprio criador.

Dessa experiência nasceu este projeto.

O objetivo é disponibilizar uma ferramenta simples que automatize determinadas tarefas de preparação do ambiente de instalação do Windows e que possa ser testada e melhorada pela comunidade.

## 🎯 Objetivos do projeto

- Ajudar a investigar erros comuns durante instalações.
- Preparar um ambiente temporário de instalação mais adequado.
- Automatizar tarefas de preparação e limpeza.
- Simplificar procedimentos técnicos através de um único script.
- Partilhar a solução com a comunidade.
- Recolher opiniões, sugestões e resultados de testes.

## ⚙️ Funcionalidades

A versão atual inclui:

- Deteção automática do instalador.
- Seleção da pasta de destino.
- Redirecionamento das variáveis TEMP e TMP.
- Utilização de SUBST para simplificar caminhos.
- Gestão de memória virtual.
- Gestão de exclusões do Windows Defender.
- Ajustes temporários de configuração do sistema.
- Limpeza após a instalação.

## 🌍 Idiomas

Está prevista uma interface bilingue:

- 🇵🇹 Português
- 🇬🇧 Inglês

O utilizador poderá escolher o idioma no início da execução.

## 🚧 Estado do projeto

**Em desenvolvimento — preparação para testes da comunidade.**

A ferramenta foi desenvolvida e testada inicialmente no ambiente do seu criador.

Ainda é necessário testar o seu comportamento em diferentes computadores, versões do Windows e configurações de hardware.

O Repack Safe Installer não garante a resolução de todos os erros `Unarc.dll` ou `ISDone.dll`.

## ⚠️ Avisos importantes

- O script executa operações que alteram determinadas configurações do Windows.
- Algumas exclusões do Windows Defender podem permanecer ativas após a instalação.
- Recomenda-se rever o código antes da execução.
- Faz sempre uma cópia de segurança dos teus dados importantes.
- Utiliza apenas instaladores e software provenientes de fontes em que confies.

## 🤝 Comunidade

Este projeto pretende ser partilhado com a comunidade.

Todos são bem-vindos a utilizar, estudar, modificar e contribuir para a sua evolução, respeitando a licença e mantendo o reconhecimento da autoria original.

Sugestões, testes e melhorias são bem-vindos!

## 👤 Autor e créditos

**Nuno Ricardo**

GitHub: [@numipiri-maker](https://github.com/numipiri-maker)

Projeto original: [Repack Safe Installer](https://github.com/numipiri-maker/Repack-Safe-Installer)

A autoria do projeto original deve ser sempre reconhecida nas versões partilhadas ou modificadas.

---

**Desenvolvido em Portugal 🇵🇹**

*Um projeto independente, nascido de um problema real e desenvolvido através de experimentação e testes.*
