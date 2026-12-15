---
name: release
description: Gera uma versão do Firebird Tools, da troca de versão ao rascunho da release no GitHub com notas. Use quando o usuário pedir "gera a versão X.Y.Z", "faz o release", "sobe a versão", "cria a tag" ou "confere o rascunho da release". Para só compilar e testar, use o subagent build-verifier.
---

# Gerar uma versão

O caminho é: versão em `develop` → PR para `master` → tag `vX.Y.Z` → o workflow [`build`](../../../.github/workflows/build.yml) cria o rascunho → notas → o usuário publica.

O pedido de gerar a versão cobre commit, push da branch, abrir os PRs e editar as notas do rascunho. São **paradas**, em que você encerra o turno dizendo o que falta:

| Parada | Quem |
|---|---|
| Merge de cada PR, com o `build` verde | usuário (*Rebase and merge*) |
| Criar e enviar a tag | você, só depois de um OK explícito |
| Publicar a release | usuário |
| Mudar regra de proteção de branch | usuário |

Ao retomar, descubra em que passo está pelo estado remoto (`git fetch --prune`, `gh pr list --state all`, `git ls-remote --tags origin`, `gh release list`) e continue dali.

## 1. Escolher a versão

Sem versão no pedido, mostre a atual (`.\releng\check-version.ps1`) e as releases (`gh release list`), proponha a próxima e pergunte.

**Pronto quando:** há um `X.Y.Z` confirmado, sem tag nem release `vX.Y.Z`.

## 2. Trocar a versão e testar

1. Com o working tree limpo (se não estiver, pare e pergunte): `git switch -c feature/versao-X.Y.Z --no-track origin/develop`.
2. Rode o `set-version` do passo 1 de "Publicar uma release" no [README](../../../README.md), com a versão nova.
3. Procure sobras: `git grep -n "<versão anterior>" -- ":!.scratch" ":!docs/adr"`. Menção a uma release antiga fica; versão do projeto escrita à mão vira `<versão>` ou a nova.
4. `.\releng\check-version.ps1 -Tag vX.Y.Z`.
5. `.\mvnw -B -ntp clean verify`.
6. `.\.agents\skills\release\scripts\test-totals.ps1`.

Os comandos Maven seguem a seção "Build e testes" do `AGENTS.md`: tente no sandbox; se falhar por bloqueio de loopback/Firebird, reexecute **apenas** o comando Maven com `BypassSandbox: true` e `NotificationTimeoutSeconds`, aguardando a notificação de conclusão sem polling manual.

**Pronto quando:** você leu `BUILD SUCCESS`, tem os totais de testes por módulo sem falhas nem erros, e o diff só troca versão. Testes pulados ou que não rodaram entram no relato.

## 3. PR para develop

Commit `Sobe a versão para X.Y.Z`, push e `gh pr create --base develop`, com a verificação do passo 2 no corpo. **Parada:** merge.

## 4. PR para master

`master` e `develop` só aceitam PR por rebase, que recria os commits com outro hash. Veja o que falta de verdade:

```
git fetch --prune origin
git cherry -v origin/master origin/develop
```

`+` é commit pendente; `-` já está em `master` com outro hash.

- **Só linhas `+`:** PR com head `develop` e base `master`.
- **Há linhas `-`:** o PR de `develop` repetiria esses commits. Crie `release/X.Y.Z` a partir de `origin/master` (`--no-track`), faça `cherry-pick` só dos `+`, na ordem, e abra o PR dessa branch. `git diff origin/develop HEAD` deve sair vazio.

Conflito, commit vazio ou diff que sobra: pare e mostre. Igualar `develop` a `master` é outra tarefa, que só começa a pedido: exige force push e o usuário tirar `develop` da regra de proteção.

**Parada:** merge.

## 5. Tag

Antes do OK, nada de tag. Depois dele, marque o commit de `origin/master` (a `master` local costuma estar atrasada):

```
git fetch --prune origin
git switch --detach origin/master
.\releng\check-version.ps1 -Tag vX.Y.Z
git tag vX.Y.Z
git push origin refs/tags/vX.Y.Z
git switch -
```

Só crie a tag se a checagem passar. A execução leva alguns segundos para aparecer em `gh run list --branch vX.Y.Z`.

**Pronto quando:** a execução da tag aparece. **Parada:** o usuário avisa quando terminar (cerca de 5 minutos).

Se ela falhar, mostre o log do passo que falhou. Apagar ou mover a tag é decisão do usuário.

## 6. Conferir o rascunho

- `gh run view <id>`: jobs `build` e `release` com sucesso.
- `gh run view <id> --log`: as linhas finais `Tests run:` de cada módulo.
- `.\.agents\skills\release\scripts\check-draft.ps1 -Tag vX.Y.Z`: estado do rascunho, os dois zips e o `SHA256SUMS.txt`, sem baixar nada.

**Pronto quando:** os três conferem e os totais de testes foram lidos.

## 7. Notas

As notas geradas pelo GitHub só repetem títulos de PR. Reescreva-as seguindo [references/notas.md](references/notas.md) e rode o `check-draft.ps1` de novo.

**Pronto quando:** o rascunho tem as notas novas e continua rascunho, e o usuário sabe quais testes manuais ainda estão em aberto. **Parada:** publicar.
