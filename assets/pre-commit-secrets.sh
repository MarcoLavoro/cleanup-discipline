#!/usr/bin/env bash
# pre-commit: rifiuta il commit se le righe AGGIUNTE nei file staged contengono un segreto
# riconoscibile. Guarda solo le righe aggiunte: non rilegge il repo.
# Installazione, falsi positivi e limiti: references/secret-hook.md della skill cleanup-discipline.
#
# Una riga che deve restare: aggiungi in coda il commento  pragma: allowlist secret
# Saltare l'hook per un commit (dopo aver guardato la riga): git commit --no-verify

set -u

# Formati noti: chiave privata, AWS, token "sk-" (OpenAI/Anthropic e simili), GitHub, Google, Slack.
STRICT='-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{20,}|AIza[0-9A-Za-z_-]{35}|xox[baprs]-[A-Za-z0-9-]{10,}'
# Assegnazione di un valore lungo a un nome che sa di segreto (senza distinzione tra maiuscole e minuscole).
GENERIC='(api[_-]?key|secret|token|passwd|password)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"'[:space:]]{16,}["'"'"']'

found=0
file=''
lineno=0

while IFS= read -r line; do
  case "$line" in
    '+++ b/'*) file="${line#+++ b/}" ;;
    '+++ '*)   file='' ;;
    '@@ '*)
      # "@@ -a,b +c,d @@": c e' il numero della prima riga aggiunta del blocco.
      lineno="${line#*+}"; lineno="${lineno%%[, ]*}"; lineno=$((lineno - 1)) ;;
    '+'*)
      lineno=$((lineno + 1))
      text="${line#+}"
      case "$text" in *'pragma: allowlist secret'*) continue ;; esac
      if printf '%s\n' "$text" | grep -Eq -e "$STRICT" \
         || printf '%s\n' "$text" | grep -Eiq -e "$GENERIC"; then
        # Mostra dove, non il testo della riga: il segreto finirebbe nel terminale e nei log.
        printf 'possibile segreto in %s:%s\n' "${file:-?}" "$lineno" >&2
        found=1
      fi
      ;;
  esac
done < <(git diff --cached -U0 --no-color --diff-filter=ACMR)

if [ "$found" -ne 0 ]; then
  {
    echo
    echo 'Commit rifiutato: togli il segreto dal codice (variabile d'"'"'ambiente o file .env non tracciato).'
    echo 'Se era gia'"'"' stato committato o condiviso, rigeneralo dal fornitore.'
    echo 'Falso positivo: aggiungi in coda alla riga il commento "pragma: allowlist secret".'
  } >&2
  exit 1
fi
exit 0
