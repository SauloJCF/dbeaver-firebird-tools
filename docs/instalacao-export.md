# Exportação de metadata e dados — instalação

Plugin `dev.fbtools.dbeaver.export` do DBeaver CE 26.2.2. Uso: `exportacao.md`. Vocabulário em `../GLOSSARY.md`, decisões em `adr/`.

## Requisitos

- DBeaver CE **26.2.2** e Firebird **5.0** (ADR 0006). O plugin foi feito para essa versão do DBeaver; outra pode não carregar.
- O zip `firebird-tools-<versão>.zip` (para gerar: "Gerar o zip de instalação" no `../README.md`). O zip do DBeaver Enterprise (`firebird-tools-ee-…`) traz só o depurador PSQL.

## Instalar

O zip é o mesmo do depurador PSQL e traz as duas features; cada uma se instala e desinstala sozinha.

1. No DBeaver: **Help > Install New Software…**

   <img src="images/help-menu-dbeaver.png" alt="Menu Help do DBeaver com Install New Software destacado" width="350">

2. Na janela *Install*, clique em **Add…**.

   <img src="images/install-new-software-window.png" alt="Janela Install com o botão Add destacado" width="700">

3. Em *Add Repository*, clique em **Archive…**, escolha o zip (sem descompactar) e clique em **Add**.

   <img src="images/adding-archive.png" alt="Diálogo Add Repository com o botão Archive e o zip escolhido no seletor de arquivos" width="700">

4. Abra a categoria **Firebird Tools** e marque **Firebird Metadata Export** (e, se quiser, também **Firebird PSQL Debugger**). Clique em **Next** até a licença, aceite e clique em **Finish**.

   <img src="images/export/install-features.jpg" alt="Lista de software com a categoria Firebird Tools e a feature Firebird Metadata Export marcada" width="800">

   Se a categoria não aparecer porque a feature já está instalada, desmarque *Hide items that are already installed*.

5. Se aparecer *Trust Authorities*, pedindo confiança em `https://dbeaver.io` (o site de atualizações do próprio DBeaver), clique em **Select All** e em **Trust Selected**.

   <img src="images/trusting-software.png" alt="Diálogo Trust Authorities com dbeaver.io, botões Select All e Trust Selected" width="600">

6. Em *Trust Artifacts*, marque a linha **Unsigned** (o plugin é interno e não é assinado) e clique em **Trust Selected**.

   <img src="images/trust-artifacts.png" alt="Diálogo Trust Artifacts com a linha Unsigned marcada e o botão Trust Selected" width="600">

7. Clique em **Restart Now**.

   <img src="images/restart-now.png" alt="Diálogo Software Updates com o botão Restart Now" width="500">

Depois do reinício aparece o menu **Firebird Tools** na barra de menus, e **Extract Metadata...** no menu de contexto de uma conexão Firebird. Veja `exportacao.md`.

## Desinstalar

**Help > Installation Information**, aba *Installed Software*: selecione **Firebird Metadata Export**, clique em **Uninstall…**, confirme e reinicie. O depurador continua instalado.

<img src="images/export/installation-details.jpg" alt="Janela DBeaver Installation Details com Firebird Metadata Export selecionado e o botão Uninstall" width="500">

## Atenção: `-clean` remove o plugin

O DBeaver guarda os plugins instalados desse jeito numa área de cache da pasta `configuration/`. Iniciá-lo com `-clean` (pela linha de comando ou no `dbeaver.ini`) apaga essa área, e o plugin some **sem nenhum aviso**: o menu **Firebird Tools** deixa de aparecer. Para voltar, instale o zip de novo (ADR 0004). Vale para qualquer extensão instalada por "Install New Software".

## Em caso de erro

O log fica no workspace do DBeaver: `%APPDATA%\DBeaverData\workspace6\.metadata\`.
