## Agent skills

### Issue tracker

Issues e specs ficam como arquivos markdown em `.scratch/<feature>/`. See `docs/agents/issue-tracker.md`.

### Triage labels

Os cinco papéis padrão (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`), registrados como linha `Status:` em cada issue. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` + `docs/adr/` na raiz. See `docs/agents/domain.md`.

## Harness do projeto (Antigravity)

- **Skills do projeto** (`.agents/skills/`): `implement-issue` (implementação ponta a ponta de issues de `.scratch/<feature>/issues/`), `release` (geração de versão, PRs, tag e notas de release) e `agent-desktop` (automação GUI do DBeaver para testes manuais).
- **Subagents especializados** (`.agents/agents/`): `architect` (ADRs, glossário e specs), `build-verifier` (execução e relatório fiel do build/testes), `code-reviewer` (revisão somente leitura) e `issue-keeper` (painel e atualização de checkboxes/`## Comments` dos issues).

## Build e testes

O build é Maven/Tycho (`.\mvnw`, na raiz; JDK 21; Windows PowerShell). Detalhes para humanos no README; o que importa a quem roda:

- Rode **sempre na raiz e por inteiro**. `-pl`/`-rf` num módulo só falham com `Could not resolve target platform specification artifact`: o `.target` é um módulo do reactor.
- `.\mvnw verify` no dia a dia. **`.\mvnw clean verify`** ao mudar a gramática, renomear ou mover classes, ou quando aparecer `X cannot be resolved` com a classe existindo (a compilação incremental do Tycho recompila só parte dos testes). Na dúvida, `clean`.
- Leva uns 2 minutos, quase tudo em testes contra o Firebird 5 local (`fbdebug-test.properties`: depurador e exportação; o banco é apagado e recriado). Sem ele, `.\mvnw verify -DskipTests` e diga que os testes **não rodaram**.
- Vale quando termina em `BUILD SUCCESS`. Ao relatar, cite `Tests run` por módulo se você o viu; não afirme o que não leu.
- **Sandbox do Antigravity:** no sandbox padrão (sem rede/loopback), o Tycho falha com `Unable to establish loopback connection` (`Java11HttpTransportFactory`) e o Firebird local fica inacessível. Não é erro do código e não adianta tentar `-o` ou flags de IPv4. Tente primeiro no sandbox; se falhar por bloqueio de rede/loopback, reexecute **apenas** o comando do Maven com `BypassSandbox: true` (usando `NotificationTimeoutSeconds`, sem polling manual). Se não puder rodar fora do sandbox ou o usuário recusar, relate o bloqueio em vez de tentar contornar.
