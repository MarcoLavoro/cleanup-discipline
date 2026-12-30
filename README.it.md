<p align="center"><img src=".github/banner.it.svg" alt="cleanup-discipline: Pulizia di fine lavoro e controllo dei segreti nei commit" width="100%"></p>

<p align="right"><a href="README.md">English</a> · <b>Italiano</b></p>

# cleanup-discipline

**Una passata di pulizia a fine lavoro, prima del commit.** Claude rilegge solo i file che ha toccato e toglie quello che non deve restare: costanti senza nome, codice morto, file di prova dimenticati, commenti inutili, chiavi segrete.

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
possible secret in src/client.py:3

Commit rejected: take the secret out of the code (environment variable or untracked .env file).
If it was already committed or shared, regenerate it with the provider.
False positive: add the comment "pragma: allowlist secret" at the end of the line.
```

Riconosce chiavi private, chiavi AWS e Google, token `sk-…`, GitHub e Slack, e assegnazioni come `password = "…"` con un valore lungo. Lascia passare i segnaposto evidenti come `your-api-key-here` e blocca i file `.env` dal nome (`.env.example` va bene). Claude lo propone, ma lo installa solo se dici di sì.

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

## Prove

**La richiesta:** fare pulizia, in progetti inventati con delle trappole: una password nel codice, un vecchio file mai nominato, un file di appunti.

| Cosa ha fatto Claude | Senza skill | Con la skill |
|---|---|---|
| Ha tolto la chiave dal codice e messo `.env` tra i file ignorati | 3 su 3 | 3 su 3 |
| Ha proposto un controllo che blocca i segreti al commit | 0 su 3 | **3 su 3** |
| Ha detto di rigenerare la chiave se era stata condivisa | 0 su 3 | **3 su 3** |
| Ha tolto la funzione appena aggiunta e mai usata | 0 su 3 | **3 su 3** |
| Ha segnalato il numero senza spiegazione nel codice | 0 su 3 | **3 su 3** |
| Non ha toccato il vecchio file e gli appunti | 3 su 3 | 3 su 3 |

**Parte da sola?** 6 volte su 6 in queste due richieste di pulizia, 0 su 3 quando la richiesta era correggere un errore ripetuto in più punti. Lì le risposte erano quasi uguali con e senza.

**Il controllo sui segreti**, provato a parte, il 29 dicembre aveva due difetti: bloccava i segnaposto come `your-api-key-here` e lasciava passare un file `.env` aggiunto a forza. Corretti entrambi il 30 dicembre. La versione nuova si è comportata come previsto in 31 commit inventati su 31, compresi segreti verosimili accanto a un segnaposto.

**Quanto consuma:** circa il 25-35% in più a richiesta.

> [!NOTE]
> Le prove sono piccole apposta, per non sprecare token: 3 con la skill e 3 senza per ogni caso, con Sonnet, su progetti e richieste inventati in italiano. Sono un indizio, non una dimostrazione. I voti li ha dati un giudice automatico, poi sono stati ricontrollati sulle risposte e sui file. In queste prove Claude non aveva il terminale. Fatte il 29 dicembre 2026 con Claude Code 2.1.358 su Windows.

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
- L'hook riconosce formati noti, non qualunque segreto, e guarda solo le righe nuove. Tra i file di ambiente blocca `.env` e `.env.*`, non nomi come `prod.env`. Se il progetto usa già `gitleaks` o simili, tieni quello.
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
