# Pre-commit hook against secrets

`assets/pre-commit-secrets.sh` blocks the commit if the **added** lines in the staged files contain a recognizable secret (private keys, AWS keys, `sk-…` tokens, GitHub tokens, Google keys, Slack tokens, assignments such as `api_key = "…"` / `password = "…"` with a long value). It also blocks `.env` and `.env.*` files by name, whatever they contain; `.env.example`, `.sample`, `.template` and `.dist` go through. It only looks at added lines: it doesn't re-read the repo and doesn't report what was already there.

It needs `bash` (on Windows, the one from Git for Windows, which git already uses for hooks). No other dependency.

## Before installing it

Check that the project doesn't already have a secret check: `gitleaks`, `detect-secrets`, `trufflehog`, a `.pre-commit-config.yaml`, a `.husky/` folder, a value in `git config core.hooksPath`. If there is one, use that: two different checks on the same commit only give twice the false positives. `gitleaks` covers many more formats than this script; the advantage of this one is that it needs no installation.

## Installation

Always ask the user to confirm: a hook changes what happens on every commit they make.

| The project has… | What to do |
|---|---|
| no hooks | copy the script to `.githooks/pre-commit` (a versioned folder) and run `git config core.hooksPath .githooks`. This way the hook travels with the repo; every clone must run the `git config` once |
| personal use only, nothing to version | copy the script to `.git/hooks/pre-commit`. `.git/hooks` is not committed: it applies to this copy only |
| husky | add a line that runs the script to `.husky/pre-commit` |
| the `pre-commit` framework | copy the script to the project's `scripts/pre-commit-secrets.sh` and add a `local` hook with `entry: bash scripts/pre-commit-secrets.sh` and `language: system` |
| its own `pre-commit` already | call the script from the existing hook, don't overwrite it |

After installing, try it: stage a file with a fake line (`api_key = "0123456789abcdef0123"`), run `git commit` and check that it is rejected; then remove the file.

## False positives

- Obvious placeholders go through by themselves: `your-api-key-here`, `insert-your-token-here`, `<your-key>`, `${VARIABLE}`, `xxxx…`. With a digit in it, a value is treated as a possible secret.
- A `.env` file that holds no secrets and has to stay (some frameworks version `.env.development`): put `# pragma: allowlist secret` on its first line. Its other lines are still checked.
- A line that has to stay (an example in the docs, a test value): add the comment `pragma: allowlist secret` at the end and the hook skips it.
- `git commit --no-verify` skips the hook for one commit: use it only after looking at the reported line.

## Limits

- Only the names `.env` and `.env.*` are blocked: `prod.env` or `.envrc` are judged by their lines, like any other file.
- It recognizes known formats, not "any secret string": a token in a proprietary format gets through. The skill's check by eye still stands.
- It doesn't look at history: a secret already committed must be regenerated with the provider, and removing it from history is a separate operation (it rewrites the commits).
