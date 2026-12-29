<p align="center"><img src=".github/banner.svg" alt="cleanup-discipline: Pulizia di fine lavoro e controllo dei segreti nei commit" width="100%"></p>

# cleanup-discipline

**Una passata di pulizia a fine lavoro, prima del commit.** Claude rilegge solo i file che ha toccato e toglie quello che non deve restare: costanti senza nome, codice morto, file di prova dimenticati, commenti inutili, chiavi segrete.

> **In English:** an end-of-task cleanup pass for Claude Code, limited to the files the task touched, plus a ready-made pre-commit hook that blocks hardcoded secrets. The skill is written in Italian.

## Perché

Il disordine non si nota subito. Un file `test2.py` lasciato lì, un `import` che non serve più, un `30` di cui nessuno ricorda il motivo: uno alla volta non pesano, dopo un mese sì.

Rileggere tutto il progetto a ogni commit costerebbe troppo. Per questo la skill guarda **solo i file del lavoro appena finito**, compresi quelli nuovi che git riassume in una riga sola.

## Cosa controlla

| | Controllo | Cosa succede |
|---|---|---|
| 1 | Numeri e stringhe «magiche» | Diventano costanti con un nome, in un posto solo |
| 2 | Codice morto | Via import, variabili, funzioni e rami inutilizzati |
| 3 | File fuori posto | Via prove, temporanei e output di build. Se un file non l'ha creato lei, prima chiede |
| 4 | Doppioni | Ogni dato ha una sola fonte, gli altri punti la richiamano |
| 5 | Commenti | Restano quelli che spiegano il perché |
| 6 | Linter e formatter | Puliti, se il progetto li usa |

Se trova un **tipo** di difetto e non un caso isolato, corregge tutte le occorrenze nello stesso giro oppure apre un'attività. Non lascia scritto «da sistemare in altri 12 file».

## Il controllo sui segreti

Nella cartella `assets/` c'è un hook per git che rifiuta il commit se le righe aggiunte contengono un segreto riconoscibile. Ecco cosa risponde davvero su una chiave finta:

```text
$ git commit -m "client"
possibile segreto in src/client.py:3

Commit rifiutato: togli il segreto dal codice (variabile d'ambiente o file .env non tracciato).
Se era gia' stato committato o condiviso, rigeneralo dal fornitore.
Falso positivo: aggiungi in coda alla riga il commento "pragma: allowlist secret".
```

Riconosce chiavi private, chiavi AWS e Google, token `sk-…`, GitHub e Slack, e assegnazioni come `password = "…"` con un valore lungo. Claude lo propone, ma lo installa solo se dici di sì.

## Installazione

I comandi sono gli stessi su Windows (PowerShell), macOS e Linux:

```bash
git clone https://github.com/MarcoLavoro/cleanup-discipline "$HOME/.claude/skills/cleanup-discipline"
```

Poi apri una sessione nuova di Claude Code. Per averla in un solo progetto, usa `.claude/skills/` dentro il progetto al posto di `$HOME/.claude/skills/`.

Per aggiornarla: `git -C "$HOME/.claude/skills/cleanup-discipline" pull`. Il nome della cartella deve restare `cleanup-discipline`.

## Come si usa

Scrivi `/cleanup-discipline`, oppure dillo a parole quando hai finito:

- «pulisci»
- «togli i residui»
- «prima di committare, dai una sistemata»

Se vuoi che parta da sola a fine lavoro, chiedilo: Claude aggiunge due righe al `CLAUDE.md` del progetto, dopo averti chiesto conferma.

## Cosa c'è dentro

| File | A cosa serve |
|---|---|
| [`SKILL.md`](SKILL.md) | Le regole e la lista di controllo finale |
| [`assets/pre-commit-secrets.sh`](assets/pre-commit-secrets.sh) | L'hook che blocca i segreti |
| [`references/secret-hook.md`](references/secret-hook.md) | Come installarlo, anche con husky o `pre-commit` |
| [`references/clean-code-checklist.md`](references/clean-code-checklist.md) | Controlli per Python, JS/TS, Go, Rust, Java e Kotlin |
| [`references/unity-gotchas.md`](references/unity-gotchas.md) | Attenzioni in più per i progetti Unity |
| [`references/claude-md-rule.md`](references/claude-md-rule.md) | La regola per farla partire da sola |

## Requisiti e limiti

- La skill non ha dipendenze. L'hook richiede `bash`: su Windows basta quello di Git.
- L'hook riconosce formati noti, non qualunque segreto, e guarda solo le righe nuove. Se il progetto usa già `gitleaks` o simili, tieni quello.
- Un segreto già finito in un commit va **rigenerato**: toglierlo dal file non lo toglie dalla storia.
- Provata su Windows, non ancora su macOS e Linux.

## Le altre skill

| Skill | Cosa fa |
|---|---|
| [`precision`](https://github.com/MarcoLavoro/precision) | Una fonte per ogni dato, niente «funziona» senza averlo eseguito |
| [`project-mapper`](https://github.com/MarcoLavoro/project-mapper) | Usa e aggiorna la mappa di un progetto |
| [`project-mapper-setup`](https://github.com/MarcoLavoro/project-mapper-setup) | Crea la mappa di un progetto |
| [`unity-project-mapper`](https://github.com/MarcoLavoro/unity-project-mapper) | Usa e aggiorna la mappa di un progetto Unity |
| [`unity-project-mapper-setup`](https://github.com/MarcoLavoro/unity-project-mapper-setup) | Crea la mappa di un progetto Unity |
| [`doc-distiller`](https://github.com/MarcoLavoro/doc-distiller) | Da PDF, Word, Excel e immagini a specifiche con le fonti |
| [`workflow-audit`](https://github.com/MarcoLavoro/workflow-audit) | Misura dove finiscono i token nelle sessioni |
| [`workflow-principles`](https://github.com/MarcoLavoro/workflow-principles) | Dodici regole per impostare il lavoro |

## Licenza

Copyright (c) 2026 MarcoLavoro. [PolyForm Strict 1.0.0](LICENSE.md): puoi usare la skill per scopi non commerciali. Non puoi ridistribuirla, modificarla né crearne opere derivate.
