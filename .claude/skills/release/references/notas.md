# Notas da release

Em português, para quem vai instalar: o que passou a ser possível, em termos do `GLOSSARY.md`, sem número de issue.

## Fontes

A base de comparação é a última release **publicada** (`gh release list --exclude-drafts`), chamada aqui de `<anterior>`.

- `git log <anterior>..vX.Y.Z` e `git diff --stat <anterior> vX.Y.Z`.
- Plugin novo ou antigo: compare os módulos em `git show <anterior>:pom.xml`.
- Uso, instalação e limites: `docs/`.
- Conteúdo de cada zip: `releng/*/category.xml`. Nomes dos zips: assets do rascunho.
- O que ainda não foi validado: critérios `- [ ]` nos issues de `.scratch/` que o diff tocou.

Cada afirmação sai de uma dessas fontes. "O código não mudou" exige o `git diff` do bundle.

## Estrutura

1. Uma frase com o principal da versão.
2. **Novidades**, uma subseção por plugin.
3. **Qual zip baixar**: tabela com versão do DBeaver, nome do arquivo e plugins; versão do Firebird exigida; `SHA256SUMS.txt`.
4. **Instalação**: resumo em uma linha, links para os guias em `https://github.com/SauloJCF/dbeaver-firebird-tools/blob/vX.Y.Z/docs/…`, e o que fazer ao atualizar, se o guia disser.
5. **Atenção**: limitações e cuidados que afetam dados ou instalação.
6. **Histórico completo**: `https://github.com/SauloJCF/dbeaver-firebird-tools/compare/<anterior>...vX.Y.Z`.

## Gravar

Escreva num arquivo temporário fora do repositório e rode `gh release edit vX.Y.Z --notes-file <arquivo>`, sem outras opções.

Depois, diga ao usuário quais afirmações das notas dependem de critério manual ainda aberto, e ofereça registrar isso nas notas.
