---
name: cleanup-discipline
description: Clean-code di fine task - sui soli file toccati (modificati e nuovi) toglie magic-number, codice morto, file di scratch o fuori posto, commenti inutili, e verifica che non restino segreti hardcoded. Usa quando CHIUDI un pezzo di codice o prima di committare, su trigger «pulisci» / «clean code» / «togli i residui» / «prima di committare», o quando invocata con /cleanup-discipline. Non a metà implementazione.
---

# Cleanup-discipline — lascia il codice più pulito di come l'hai trovato

Il caos non si nota subito ma si paga dopo. Questa skill è una **fase di chiusura**: gira a fine task, sui soli file toccati, per non far passare cruft in un commit.

## Scope: solo i file toccati (non tutto il repo)

Il costo in token dipende da **cosa leggi**: rileggere l'intero codebase è spreco, e rifattorizzare file che il task non ha toccato allarga il commit senza che nessuno l'abbia chiesto. L'elenco si prende così:

| Situazione | Elenco dei file del task |
|---|---|
| Lavoro non ancora committato | `git status --porcelain --untracked-files=all` |
| Lavoro già committato sul branch (status vuoto) | `git diff --name-only $(git merge-base HEAD <base>)..HEAD`, dove `<base>` è il branch da cui parte il lavoro (`main`, `master`, `develop`: guarda `git branch`; in dubbio chiedi) |
| Progetto senza git | i file che hai creato o modificato in questa sessione; se non li conosci chiedi all'utente, non ripiegare su «tutto il progetto» |

`--untracked-files=all` conta: senza, git riassume una cartella nuova in una riga sola (`?? export/`) e i file al suo interno, cioè proprio gli scratch e i temporanei creati durante il task, non compaiono. `git diff --name-only` da solo non basta per lo stesso motivo: non elenca i file nuovi.

## Cosa controllare (a giudizio)

1. **Magic-number / magic-string** → costante nominata; config in un posto solo, non sparsa.
2. **Codice morto** → import, variabili, funzioni, branch e file inutilizzati: via. Rimuovi i residui di codice clonato o sostituito.
3. **File al posto giusto** → niente scratch/temp/output di build nel repo; naming coerente. I file `??` dell'elenco sono i primi sospetti: o servono (e vanno aggiunti) o sono residui (e vanno tolti). Prima di cancellarne uno che non hai creato tu, chiedi.
4. **Una sola fonte di verità** per ogni dato/config; gli altri punti la referenziano, non la duplicano.
5. **Commenti** → spiega il *perché*, non l'ovvio; niente codice commentato lasciato lì.
6. **Linter/formatter** del linguaggio puliti, se il progetto li ha (è il primo passo, non l'ultimo).

## Bonifica nello stesso giro della scoperta

Quando capisci una **classe** di difetto (non la singola occorrenza), o esegui subito la passata meccanica su tutte le occorrenze, o apri un task tracciato. Un conteggio di occorrenze residue scritto dentro un documento **non è un piano**: il gotcha resta latente e ritorna.

Regola pratica: se stai per scrivere «il pattern è ancora presente in ~N file», quello è il momento della passata, non della nota.

## Segreti → un hook, non solo questa skill

Trovare segreti hardcoded (`sk-…`, `AKIA…`, `-----BEGIN … PRIVATE KEY-----`) è un lavoro **meccanico**: una regex lo fa in modo deterministico, a zero token, e non può dimenticarsene, mentre un controllo a giudizio può mancarlo. Se il progetto non ha già un controllo sui segreti, proponi all'utente l'hook pronto in `assets/pre-commit-secrets.sh` (installazione in `references/secret-hook.md`). Questa skill resta il secondo controllo, a occhio, sui file toccati. Un segreto già finito in un commit va **rigenerato**: toglierlo dal file non lo toglie dalla history.

## Checklist di chiusura

- [ ] Niente magic-number; costanti nominate.
- [ ] Niente codice morto o residui; niente file di scratch (nessun `??` non voluto).
- [ ] Niente segreti nel codice (verso terzi solo `.env.example`).
- [ ] File nelle cartelle giuste, naming coerente; nessuna duplicazione introdotta.
- [ ] Linter/formatter/type-check verdi; test verdi.
- [ ] Messaggio di commit nella convenzione del progetto (guarda `git log`); se non ce n'è una, conventional commit.

## Cosa aprire, e quando

| Situazione | File |
|---|---|
| Progetto Unity | `references/unity-gotchas.md` |
| Serve la checklist per linguaggio (Python, JS/TS, Go, Rust, Java/Kotlin), come trovare il cruft, refactor in sicurezza | `references/clean-code-checklist.md` |
| Il progetto non ha un controllo sui segreti, o l'utente lo chiede | `references/secret-hook.md` + `assets/pre-commit-secrets.sh` |
| L'utente vuole che il cleanup parta da solo a fine task, o stai invocando la skill a mano per la seconda volta nello stesso progetto | `references/claude-md-rule.md` |

## Rispetto ai comandi integrati di Claude Code

Se sono disponibili, `/simplify` rivede il codice modificato per riuso, semplificazione ed efficienza, e `/code-review` cerca bug nel diff: non rifare il loro lavoro. Questa skill copre quello che non guardano: file non tracciati lasciati nel repo, segreti, file fuori posto, classi di difetto da bonificare, convenzioni del progetto.
