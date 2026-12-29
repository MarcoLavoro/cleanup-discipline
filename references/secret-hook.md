# Hook pre-commit contro i segreti

`assets/pre-commit-secrets.sh` blocca il commit se le righe **aggiunte** nei file staged contengono un segreto riconoscibile (chiavi private, chiavi AWS, token `sk-…`, token GitHub, chiavi Google, token Slack, assegnazioni `api_key = "…"` / `password = "…"` con un valore lungo). Guarda solo le righe aggiunte: non rilegge il repo e non segnala ciò che c'era già.

Serve `bash` (su Windows quello di Git for Windows, che git usa già per gli hook). Nessun'altra dipendenza.

## Prima di installarlo

Controlla che il progetto non abbia già un controllo sui segreti: `gitleaks`, `detect-secrets`, `trufflehog`, un `.pre-commit-config.yaml`, una cartella `.husky/`, un valore in `git config core.hooksPath`. Se c'è, usa quello: due controlli diversi sullo stesso commit danno solo falsi positivi doppi. `gitleaks` copre molti più formati di questo script; questo ha il pregio di non richiedere installazioni.

## Installazione

Chiedi sempre conferma all'utente: un hook cambia cosa succede a ogni suo commit.

| Il progetto ha… | Cosa fare |
|---|---|
| niente hook | copia lo script in `.githooks/pre-commit` (cartella versionata) e lancia `git config core.hooksPath .githooks`. Così l'hook viaggia col repo; ogni clone deve rilanciare il `git config` una volta |
| solo uso personale, niente da versionare | copia lo script in `.git/hooks/pre-commit`. `.git/hooks` non viene committata: vale solo per questa copia |
| husky | aggiungi una riga che lancia lo script in `.husky/pre-commit` |
| framework `pre-commit` | copia lo script in `scripts/pre-commit-secrets.sh` del progetto e aggiungi un hook `local` con `entry: bash scripts/pre-commit-secrets.sh` e `language: system` |
| già un `pre-commit` suo | richiama lo script dall'hook esistente, non sovrascriverlo |

Dopo l'installazione provalo: metti in stage un file con una riga finta (`api_key = "0123456789abcdef0123"`), lancia `git commit` e verifica che venga rifiutato; poi togli il file.

## Falsi positivi

- Una riga che deve restare (un esempio in documentazione, un valore di test): aggiungi in coda il commento `pragma: allowlist secret` e l'hook la salta.
- `git commit --no-verify` salta l'hook per un commit: usalo solo dopo aver guardato la riga segnalata.

## Limiti

- Riconosce formati noti, non «qualunque stringa segreta»: un token in un formato proprietario passa. Il controllo a occhio della skill resta.
- Non guarda la history: un segreto già committato va rigenerato dal fornitore, e toglierlo dalla history è un'operazione a parte (riscrive i commit).
