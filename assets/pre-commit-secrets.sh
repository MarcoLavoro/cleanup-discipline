#!/usr/bin/env bash
# pre-commit: rejects the commit if the lines ADDED in the staged files contain a recognizable
# secret. It only looks at added lines: it doesn't re-read the repo.
# Installation, false positives and limits: references/secret-hook.md in the cleanup-discipline skill.
#
# A line that has to stay: add this comment at the end of it  pragma: allowlist secret
# Skipping the hook for one commit (after looking at the line): git commit --no-verify

set -u

# Known formats: private key, AWS, "sk-" tokens (OpenAI/Anthropic and the like), GitHub, Google, Slack.
STRICT='-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{20,}|AIza[0-9A-Za-z_-]{35}|xox[baprs]-[A-Za-z0-9-]{10,}'
# A long value assigned to a name that sounds like a secret (case-insensitive).
GENERIC='(api[_-]?key|secret|token|passwd|password)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"'[:space:]]{16,}["'"'"']'

found=0
file=''
lineno=0

while IFS= read -r line; do
  case "$line" in
    '+++ b/'*) file="${line#+++ b/}" ;;
    '+++ '*)   file='' ;;
    '@@ '*)
      # "@@ -a,b +c,d @@": c is the number of the first added line in the block.
      lineno="${line#*+}"; lineno="${lineno%%[, ]*}"; lineno=$((lineno - 1)) ;;
    '+'*)
      lineno=$((lineno + 1))
      text="${line#+}"
      case "$text" in *'pragma: allowlist secret'*) continue ;; esac
      if printf '%s\n' "$text" | grep -Eq -e "$STRICT" \
         || printf '%s\n' "$text" | grep -Eiq -e "$GENERIC"; then
        # Show where, not the text of the line: the secret would end up in the terminal and in logs.
        printf 'possible secret in %s:%s\n' "${file:-?}" "$lineno" >&2
        found=1
      fi
      ;;
  esac
done < <(git diff --cached -U0 --no-color --diff-filter=ACMR)

if [ "$found" -ne 0 ]; then
  {
    echo
    echo 'Commit rejected: take the secret out of the code (environment variable or untracked .env file).'
    echo 'If it was already committed or shared, regenerate it with the provider.'
    echo 'False positive: add the comment "pragma: allowlist secret" at the end of the line.'
  } >&2
  exit 1
fi
exit 0
