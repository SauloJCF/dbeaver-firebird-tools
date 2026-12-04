# Exportação de metadata e dados — uso

Plugin `dev.fbtools.dbeaver.export` do DBeaver CE 26.2.2: gera, para um banco Firebird 5, um **Script de metadata** (DDL) e um **Script de dados** (`INSERT`s). Instalação: `instalacao-export.md`. Vocabulário em `../GLOSSARY.md`, decisões em `adr/`.

Os prints usam o banco de exemplo `samples/sample-db`.

## Como abrir

Conecte-se ao banco e use um destes caminhos:

- botão direito na conexão, no navegador do DBeaver > **Extract Metadata...**;

  <img src="images/export/context-menu.jpg" alt="Menu de contexto da conexão SAMPLE.FDB com o item Extract Metadata" width="360">

- menu **Firebird Tools > Extract Metadata...**, com a conexão selecionada no navegador ou com um editor dela ativo.

  <img src="images/export/firebird-tools-menu.jpg" alt="Menu Firebird Tools aberto com o item Extract Metadata" width="530">

O comando só vale para conexões Firebird. Antes de abrir o wizard, o plugin lê a lista de objetos do banco.

O wizard tem quatro abas: **Objects**, **Data**, **Options** e **Output**. **Finish** fica ativo quando há pelo menos um objeto em *Objects* ou uma tabela em *Data*, e pode ser usado de qualquer aba.

## 1. Objects: o que entra no Script de metadata

À esquerda, a árvore dos objetos do banco, por tipo, com a quantidade de cada um. À direita, os selecionados.

<img src="images/export/wizard-objects.jpg" alt="Aba Objects com a procedure SP_FATURA_PEDIDO e os objetos relacionados na lista de selecionados" width="500">

| Botão | O que faz |
|---|---|
| **Add >** | Adiciona os itens marcados na árvore. Marcar o nome de um grupo (por exemplo *Tables*) adiciona todos os objetos dele. |
| **< Remove** | Tira os itens marcados na lista da direita. |
| **Add related objects** | Traz o que a seleção precisa para rodar: domínios, generators, exceptions, rotinas, tabelas e views de que ela depende. |
| **Extract all** | Seleciona tudo. |
| **Clear** | Esvazia a seleção. |

No print, só a procedure `SP_FATURA_PEDIDO` foi adicionada. **Add related objects** trouxe cinco tabelas, as procedures `SP_TOTAL_PEDIDO` e `SP_VALOR_ITEM` e a function `FN_DESCONTO`.

Sem nenhum objeto aqui, o Script de metadata não é gerado: sai só o de dados.

## 2. Data: o que entra no Script de dados

À esquerda, as tabelas do banco. À direita, as que terão os dados exportados. A escolha é independente da aba *Objects*.

<img src="images/export/wizard-data.jpg" alt="Aba Data com ITEM_PEDIDO e as tabelas pai CLIENTE, PEDIDO e PRODUTO escolhidas" width="500">

**Add >**, **< Remove**, **All** e **Clear** montam a lista. **Add related** traz as tabelas referenciadas por FK, transitivamente. No print, `ITEM_PEDIDO` foi adicionada e **Add related** trouxe `PEDIDO`, `PRODUTO` e `CLIENTE` (pai de `PEDIDO`).

A lista não mostra a ordem de gravação: os `INSERT`s saem em ordem de FK (ver "Script de dados").

## 3. Options

<img src="images/export/wizard-options.jpg" alt="Aba Options com os grupos Geral, Metadata, Grants e Dados nos valores padrão" width="500">

O print mostra os valores padrão. As escolhas ficam lembradas para a próxima vez.

**Geral**

- *Incluir `CREATE DATABASE`*: escreve só o `CREATE DATABASE`, sem usuário nem senha e sempre com `DEFAULT CHARACTER SET`. Não há `CONNECT`.
- *Sem cabeçalho `SET SQL DIALECT` / `SET NAMES`*: o DBeaver recusa esses comandos no editor; marque para rodar o script lá. Vale para os dois scripts.

**Metadata**

- *Set generators* (ligado): `SET GENERATOR` com o valor atual.
- *Incluir descrições* (ligado): `COMMENT ON` (a saída é sempre `COMMENT ON`).
- *Decode domains*: colunas e parâmetros saem com o tipo do domínio (o `CHECK` do domínio não vai).
- *`CREATE OR ALTER`* para views, procedures, functions e triggers.
- *Não usar `SET TERM`*: rotinas terminam em `END;`. Nem o `isql` nem o DBeaver rodam esse formato; use só se a ferramenta de destino separar os statements por conta própria.
- *Always quote identifiers*.
- *`CHARACTER SET` / `COLLATE` em todas as colunas de texto*.
- *`COMPUTED BY` separado*: `ALTER TABLE … ADD` depois do `CREATE TABLE`.
- *`SEQUENCE` no lugar de `GENERATOR`* (com `START WITH` e `INCREMENT` quando preciso).

**Grants**

- *Extrair privilégios* (ligado): os `GRANT`s.
- *Só os privilégios dos objetos selecionados* (ligado): disponível quando a opção acima está marcada.

**Dados**

- Formato de data e de data e hora: padrões do `DateTimeFormatter` do Java; vazio usa o ISO.
- *Prefixo ANSI*: `DATE '…'`, `TIMESTAMP '…'`.
- *Remover espaços finais* e *remover caracteres de controle* dos textos.
- *Extrair BLOBs*: texto inline e binário em `x'…'`. Desmarcado (padrão), as colunas BLOB ficam fora do `INSERT` e a extração avisa.
- *`COMMIT WORK` a cada N registros* (padrão 500) e ao fim de cada tabela.

## 4. Output: onde gravar

<img src="images/export/wizard-output.jpg" alt="Aba Output com o arquivo, a codificação, o limite de tamanho e a opção Abrir no editor ao terminar" width="500">

- **Arquivo:** o do Script de metadata. O padrão é `<conexão>_<AAAAMMDD-HHMM>.sql`, na última pasta usada (na primeira vez, a pasta do usuário). **Procurar...** abre o seletor.
- **Codificação do arquivo:** *Charset padrão do banco* ou *UTF-8* (ver "Charset e codificação").
- **Limit file size (MB):** divide o Script de dados; `0` não divide.
- **Abrir no editor ao terminar:** abre só o Script de metadata.

Os dados vão para um script à parte, `<arquivo>_data.sql`. Com limite de tamanho, ele se divide em `<arquivo>_data_001.sql`, `_002`…

## Executar e conferir o resultado

Clique em **Finish**. A extração roda em **background**, com progresso na barra do DBeaver, e a interface continua livre. **Cancelar** para a leitura e apaga os arquivos que a extração escreveu; uma falha também.

Se houver avisos, um diálogo lista os arquivos gravados e os avisos. Com **Abrir no editor ao terminar**, o Script de metadata abre num editor SQL:

<img src="images/export/result-editor.jpg" alt="Script de metadata gerado aberto no editor SQL, com o cabeçalho SET SQL DIALECT e SET NAMES e os CREATE TABLE" width="700">

O Script de dados da mesma extração começa assim:

```sql
SET SQL DIALECT 3;
SET NAMES UTF8;

/* Data: CLIENTE */

INSERT INTO CLIENTE (ID, NOME, CIDADE, LIMITE, ATIVO) VALUES (1, 'ANA SOUZA', 'Sao Paulo', 5000, 1);
INSERT INTO CLIENTE (ID, NOME, CIDADE, LIMITE, ATIVO) VALUES (2, 'BRUNO LIMA', 'Rio de Janeiro', 2500, 1);
```

## Fases do Script de metadata

O script sai em **Fases**, na ordem em que o Firebird aceita (ADR 0007, revista pela 0011):

1. collations, BLOB filters, UDFs, domínios, generators/sequences, exceptions, roles e mappings (ordem do código; a spec lista as UDFs e as collations depois das exceptions);
2. tabelas só com chave primária e única; colunas `COMPUTED BY` separadas (só com a opção *`COMPUTED BY` separado*; no padrão ficam no `CREATE TABLE`);
3. views que não leem Rotina, em ordem topológica;
4. **Cabeçalhos vazios** de packages, functions e procedures (resolvem chamadas cíclicas);
5. índices, checks e FKs;
6. corpos das rotinas, intercalados com as views que as leem;
7. triggers (de tabela, de banco e de DDL);
8. `SET GENERATOR`, publication, descrições e grants.

Tudo é lido de `RDB$*` direto (ADR 0007). Rotinas UDR saem como `EXTERNAL NAME`.

### O que a extração avisa

- **Sem ordem possível** (ADR 0011): coluna `COMPUTED BY`, índice de expressão ou `CHECK` que chama Rotina; o script só roda num banco onde a Rotina já exista. E ciclo entre corpo e view (Rotina que lê view que lê a própria Rotina); o script falha nesse ponto.
- **FKs circulares entre tabelas** do Script de dados: rode o script com as FKs dessas tabelas desativadas.
- Colunas com charset `NONE` e conexão com charset diferente do banco (ver abaixo).
- Caracteres que a codificação do arquivo não representa, e colunas BLOB deixadas de fora.

## Script de dados

- `INSERT`s **em ordem de FK** (pais antes de filhas) e lidos **em streaming**: uma tabela de milhões de registros não fica na memória.
- Colunas `COMPUTED BY` ficam de fora e as colunas `GENERATED ALWAYS AS IDENTITY` fazem o `INSERT` sair com `OVERRIDING SYSTEM VALUE`.
- **Triggers disparam nos `INSERT`s.** O script de metadata cria os triggers, e rodar o de dados depois os dispara (o IBExpert grava os dados antes deles). Para carregar os dados como estão, rode o de dados **antes** de criar os triggers, ou desative-os (`ALTER TRIGGER … INACTIVE`) e reative ao fim. A extração não faz isso sozinha.
- **Colunas array** não são suportadas no Script de dados (ADR 0010, ainda proposta): a extração **falha**, dizendo a coluna, e não deixa arquivo parcial. Desmarque essa tabela na aba Data.
- "Limit file size" divide o script em arquivos numerados em sequência, cada um com seu cabeçalho; rode-os na ordem.

## Charset e codificação (ADR 0009)

O arquivo usa por padrão o **charset padrão do banco** (e o `SET NAMES` correspondente); UTF-8 é a alternativa. Para que colunas `NONE` de um banco `WIN1252` cheguem byte a byte e os acentos se preservem, **a conexão do DBeaver deve usar o charset do banco**: a extração usa o que a conexão tem configurado e só **avisa** quando é diferente (com outro charset os acentos saem trocados).

**A senha nunca vai para o arquivo.** Rode o script com o `isql` informando usuário e senha na linha de comando, ou com `CONNECT` por sua conta.

## Rodar o script gerado

- `isql`: `isql -i script.sql` (com `SET TERM`, que é o padrão).
- DBeaver: abra o `.sql` no editor SQL, escolha a conexão destino (o editor aberto pela extração vem sem conexão, `<none>`) e execute como script (**Alt+X**). Marque *Sem cabeçalho* na extração.

Rode primeiro o Script de metadata e depois o de dados, atento aos triggers (ver "Script de dados").

## Atenção: `-clean` remove o plugin

Como o depurador, o plugin foi instalado por **Install New Software**, e o DBeaver iniciado com `-clean` apaga essa área sem aviso: o menu **Firebird Tools** some. Instale o zip de novo (ADR 0004). Detalhes em `instalacao-export.md`.

## Limites

Fora do escopo: aba IBEBlock, `REINSERT`, "Exclude IBE$/TMP$", `UPDATE … DESCRIBE`, CSV/JSON (use o Data Transfer do DBeaver) e valores de colunas array. Servidores que não sejam Firebird 5 podem funcionar, sem garantia.
