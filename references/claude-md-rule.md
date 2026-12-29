# Regola di cleanup nel CLAUDE.md del progetto

Perché il cleanup parta **da solo a fine task** serve un promemoria sempre attivo nel CLAUDE.md: due righe, costo di contesto quasi nullo. Una skill da ricordarsi di invocare vale meno di una riga che c'è sempre.

0. `Grep` della sentinella `<!-- cleanup-rules:start -->` in `<ProjectRoot>/CLAUDE.md`. Presente → la regola c'è già: fermati qui.
1. Il CLAUDE.md target è **sempre quello del progetto corrente**: `<ProjectRoot>/CLAUDE.md`. Non scrivere nel CLAUDE.md globale dell'utente (`~/.claude/CLAUDE.md`): la regola varrebbe per ogni progetto senza che nessuno l'abbia deciso.
2. Se il file non esiste, proponi di crearlo (se il progetto usa i template di questo repo, parti da `templates/GENERIC/CLAUDE.md` o `templates/UNITY/CLAUDE.md`).
3. Chiedi: *«Aggiungo la regola di cleanup al CLAUDE.md così parte a fine task?»* Se sì, **appendi** in fondo questo blocco esatto (sentinelle incluse):

```markdown
<!-- cleanup-rules:start -->
## Pulizia (skill `cleanup-discipline`)
- A fine task, prima di committare: esegui `/cleanup-discipline` sui soli file toccati (`git status --porcelain --untracked-files=all`).
- No magic-number, no codice morto, no file fuori posto; commenta il perché. Segreti mai hardcoded (solo `.env.example`).
<!-- cleanup-rules:end -->
```

La sentinella è la garanzia anti-doppione: alla prossima esecuzione il passo 0 la trova e si ferma. Per modificare la regola, edita **tra** le sentinelle, non aggiungere un secondo blocco.
