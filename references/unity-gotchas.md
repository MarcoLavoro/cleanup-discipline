# Gotcha Unity (solo se il progetto è Unity)

Classi di difetto che si documentano bene e si bonificano poco. Cercali sui file toccati dal task, non su tutto il repo:

- **fake null**: `GetComponent<T>() ?? AddComponent<T>()` non aggiunge mai il componente — l'operatore `??` non vede il fake null di Unity. Serve `if (x == null)`.
- **`JsonUtility` oggetto fantasma**: i campi di tipo classe `[Serializable]` **non sono mai null** dopo la deserializzazione, anche se assenti nel JSON. Vale per ogni campo opzionale annidato: il null-check va sul contenuto, non sul riferimento.
- **`Hide()` in `Awake`/`Start`** sul pannello che si toggla: l'inizializzazione compete col toggle e vince a caso.
- **`LogAssert.Expect`** sugli error log attesi nei test, altrimenti il test fallisce per un errore che è previsto.

Trovata una di queste classi → vale la regola "bonifica nello stesso giro della scoperta" di SKILL.md: passata su tutte le occorrenze, o task tracciato.
