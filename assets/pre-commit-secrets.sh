#!/usr/bin/env bash
# pre-commit: rejects the commit if the lines ADDED in the staged files contain a recognizable
# secret, or if a .env file is staged. It only looks at what is staged: it doesn't re-read the repo.
# Installation, false positives and limits: references/secret-hook.md in the cleanup-discipline skill.
#
# A line that has to stay: add this comment at the end of it  pragma: allowlist secret
# A .env file that has to stay: put the same comment on its first line (its lines are still checked).
# Skipping the hook for one commit (after looking at the line): git commit --no-verify

set -u

# Known formats: private key, AWS, "sk-" tokens (OpenAI/Anthropic and the like), GitHub, Google, Slack.
STRICT='-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{20,}|AIza[0-9A-Za-z_-]{35}|xox[baprs]-[A-Za-z0-9-]{10,}'
# A long value assigned to a name that sounds like a secret (case-insensitive).
GENERIC='(api[_-]?key|secret|token|passwd|password)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"'[:space:]]{16,}["'"'"']'
# Values that are clearly an example. Letters and separators only: a digit makes it a possible secret.
# They only excuse GENERIC, never the known formats.
PLACEHOLDER='^(<[^<>]+>|\$\{[A-Za-z_][A-Za-z0-9_.]*\}|\{\{[^{}]+\}\}|[xX]+|[*]+|[.]+|your[-_]([a-z]+[-_])*(key|token|secret|password|passwd|value|here)([-_][a-z]+)*|(insert|enter|put|paste|replace|change)[-_]([a-z]+[-_])*(here|this|me))$'

# True if the line assigns a long value to a secret-sounding name and the value is not an example.
# Every assignment on the line counts: an example must not hide a real secret next to it.
has_generic_secret() {
  local rest="$1" match value verdict=1
  shopt -s nocasematch
  while [[ $rest =~ $GENERIC ]]; do
    match="${BASH_REMATCH[0]}"
    rest="${rest#*"$match"}"
    value="${match%?}"
    value="${value##*[\"\']}"
    if ! [[ $value =~ $PLACEHOLDER ]]; then verdict=0; break; fi
  done
  shopt -u nocasematch
  return "$verdict"
}

found=0
env_found=0

# .env files are judged by name: their values have no quotes and often no recognizable format.
while IFS= read -r -d '' path; do
  name="${path##*/}"
  case "$name" in
    .env.example|.env.sample|.env.template|.env.dist|.env.*.example|.env.*.sample|.env.*.template|.env.*.dist) continue ;;
    .env|.env.*) ;;
    *) continue ;;
  esac
  IFS= read -r first < <(git show ":$path" 2>/dev/null) || true
  case "$first" in *'pragma: allowlist secret'*) continue ;; esac
  printf 'environment file in the commit: %s\n' "$path" >&2
  env_found=1
done < <(git diff --cached --name-only -z --diff-filter=ACMR)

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
      if [[ $text =~ $STRICT ]] || has_generic_secret "$text"; then
        # Show where, not the text of the line: the secret would end up in the terminal and in logs.
        printf 'possible secret in %s:%s\n' "${file:-?}" "$lineno" >&2
        found=1
      fi
      ;;
  esac
done < <(git diff --cached -U0 --no-color --diff-filter=ACMR)

if [ "$env_found" -ne 0 ]; then
  {
    echo
    echo 'Commit rejected: a .env file must stay out of git. Take it out with: git rm --cached <file>'
    echo 'and add it to .gitignore. Only .env.example goes in the repo.'
    echo 'If it holds no secrets and has to stay: put "# pragma: allowlist secret" on its first line.'
  } >&2
fi
if [ "$found" -ne 0 ]; then
  {
    echo
    echo 'Commit rejected: take the secret out of the code (environment variable or untracked .env file).'
    echo 'If it was already committed or shared, regenerate it with the provider.'
    echo 'False positive: add the comment "pragma: allowlist secret" at the end of the line.'
  } >&2
fi
[ "$found" -eq 0 ] && [ "$env_found" -eq 0 ]
