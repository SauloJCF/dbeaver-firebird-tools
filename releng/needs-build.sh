#!/usr/bin/env bash
# Decide se um PR precisa do build. Lê da entrada uma linha por arquivo, "status<TAB>nome<TAB>nome anterior", e imprime
# "false" só quando todos são documentação ou harness. Na dúvida, "true".
set -euo pipefail

code=false
files=0
while IFS=$'\t' read -r status name previous || [ -n "$status" ]; do
    [ -n "$status" ] || continue
    files=$((files + 1))
    # Num renomeado, o nome antigo também conta: mover código para docs/ não escapa do build.
    for path in "$name" "$previous"; do
        case "$path" in
            '') ;;
            # Os testes acham a raiz do repositório por este arquivo: o conteúdo pode mudar, o nome não.
            GLOSSARY.md) [ "$status" = modified ] || code=true ;;
            docs/* | .scratch/* | .claude/* | .agents/* | .opencode/* | skills-lock.json | LICENSE | NOTICE) ;;
            # Antes de *.md: fora das pastas acima, só os .md da raiz podem pular.
            */*) code=true ;;
            *.md) ;;
            *) code=true ;;
        esac
    done
done

if [ "$files" -eq 0 ]; then
    code=true
fi
echo "$code"
