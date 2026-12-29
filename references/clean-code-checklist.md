# Clean-code checklist (per linguaggio)

Approfondimento della skill `cleanup-discipline`. Carica on-demand. Regola trasversale:
**lascia il codice più pulito di come l'hai trovato**, e non far passare cruft in un commit.

## Trasversale (qualunque linguaggio)
- **Magic-number/string** → costante nominata; bilanciamento/config in un posto solo.
- **Codice morto** → import, variabili, funzioni, branch e file inutilizzati: via.
- **Segreti** → mai hardcoded, mai nel bundle/client, mai committati; solo `.env.example`. Controlla anche la history.
- **Duplicazione** → una sola fonte di verità; gli altri punti la referenziano.
- **Naming** → dice l'intento; coerente col resto del file/modulo.
- **Commenti** → spiega il *perché*, non l'ovvio; niente codice commentato lasciato lì.
- **File al posto giusto** → niente scratch/test temporanei nel repo; struttura coerente.

## Python
- `ruff`/`flake8` + `black` (format) + `mypy`/`pyright` (type) puliti.
- Niente `import *`; niente import inutilizzati; `__all__` se è una libreria.
- Niente mutable default arg (`def f(x=[])`); context manager per risorse (`with`).
- Config via `pydantic-settings`/env, non costanti sparse. `requirements`/`pyproject` allineati al codice.

## JavaScript / TypeScript
- `eslint` + `prettier` puliti; in TS niente `any` gratuito, niente `@ts-ignore` silenziosi.
- Niente `console.log` di debug residui; niente import non usati (il linter li trova).
- Stato e config separati dal codice di rendering; niente segreti nel bundle client (finiscono pubblici!).
- `package.json` coerente; niente dipendenze non usate (`depcheck`).

## Go
- `gofmt`/`goimports` + `go vet` + `golangci-lint` puliti.
- Errori gestiti, non ignorati (`_ =` solo se intenzionale e commentato); niente `panic` per flusso normale.
- Niente variabili globali mutabili condivise; niente codice generato editato a mano (`*.gen.go`).

## Rust
- `cargo fmt` + `cargo clippy` senza warning.
- Niente `unwrap()`/`expect()` nei path di produzione senza motivo; `Result`/`?` per gli errori.
- `unsafe` solo se necessario e commentato col perché dell'invariante.

## Java / Kotlin
- Formatter (google-java-format/ktlint) + linter puliti; niente import wildcard.
- Risorse chiuse (try-with-resources / `use`); niente `null` dove un `Optional`/nullable type serve.
- Niente segreti in `application.properties` committati; profili/secret esterni.

## Come TROVARE il cruft (non solo evitarlo)
- Linter/formatter del linguaggio = primo passo, sempre.
- Cerca i marker: `TODO`, `FIXME`, `XXX`, `HACK`, `console.log`, `print(`, `debugger`.
- Cerca i segreti: pattern di chiavi (`sk-`, `AKIA`, `-----BEGIN ... PRIVATE KEY-----`), `gitleaks` se disponibile.
- File sospetti: `*.tmp`, `*.bak`, `scratch*`, `test_*` fuori dalla cartella test, output di build committati.
- Dipendenze morte: strumento del linguaggio (`depcheck`, `cargo-udeps`, `go mod tidy`).

## Refactor in sicurezza
- Un cambiamento per commit, con messaggio che dice il *perché*.
- Test verdi **prima** (baseline) e **dopo**; se non ci sono test sul pezzo, aggiungili prima di rifattorizzare.
- Rinomina con lo strumento (IDE/LSP), non a mano, per non perdere riferimenti.
- Niente refactor "opportunistico" mescolato a una fix: separa i commit.

## Checklist di chiusura
- [ ] Linter + formatter + type-check verdi.
- [ ] Niente magic-number, codice morto, segreti, file di scratch.
- [ ] Niente duplicazione introdotta; naming coerente.
- [ ] Test verdi (baseline e dopo); messaggio di commit nella convenzione del progetto.
- [ ] Memoria di progetto aggiornata se il cambiamento è architetturale.
