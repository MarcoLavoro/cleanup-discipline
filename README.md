<p align="center"><img src=".github/banner.svg" alt="cleanup-discipline: End-of-task cleanup and a secret check on commits" width="100%"></p>

<p align="right"><b>English</b> · <a href="README.it.md">Italiano</a></p>

# cleanup-discipline

**A cleanup pass at the end of a task, before you commit.** Claude re-reads only the files it touched and removes what shouldn't stay: unnamed constants, dead code, forgotten test files, useless comments, secret keys.

## Why

Clutter doesn't show right away. A `test2.py` left behind, an `import` nobody needs, a `30` whose reason everyone forgot: one at a time they don't matter, a month later they do.

Re-reading the whole project before every commit would cost too much. So the skill looks **only at the files of the task you just finished**, including the new ones that git sums up in a single line.

## What it checks

| | Check | What happens |
|---|---|---|
| 1 | Magic numbers and strings | They become named constants, in one place |
| 2 | Dead code | Unused imports, variables, functions and branches go |
| 3 | Misplaced files | Test scraps, temporary files and build output go. If Claude didn't create a file, it asks first |
| 4 | Duplicates | Each piece of data has one source, everything else refers to it |
| 5 | Comments | The ones that explain why stay |
| 6 | Linter and formatter | Clean, if the project uses them |

When it finds a **kind** of defect rather than a one-off, it fixes every occurrence in the same pass or opens a task. It doesn't leave a "still to fix in 12 other files" note.

## The secret check

The `assets/` folder holds a git hook that rejects the commit when the added lines contain a recognizable secret. This is its real output on a fake key:

```text
$ git commit -m "client"
possible secret in src/client.py:3

Commit rejected: take the secret out of the code (environment variable or untracked .env file).
If it was already committed or shared, regenerate it with the provider.
False positive: add the comment "pragma: allowlist secret" at the end of the line.
```

It recognizes private keys, AWS and Google keys, `sk-…`, GitHub and Slack tokens, and assignments such as `password = "…"` with a long value. It lets obvious placeholders such as `your-api-key-here` through, and blocks `.env` files by name (`.env.example` is fine). Claude suggests the hook, but installs it only if you say yes.

## Installation

The commands are the same on Windows (PowerShell), macOS and Linux:

```bash
git clone https://github.com/MarcoLavoro/cleanup-discipline "$HOME/.claude/skills/cleanup-discipline"
```

Then open a new Claude Code session. To have it in one project only, use `.claude/skills/` inside the project instead of `$HOME/.claude/skills/`.

To update it: `git -C "$HOME/.claude/skills/cleanup-discipline" pull`. The folder must keep the name `cleanup-discipline`.

> [!NOTE]
> The skill's instructions are in English; Claude answers in the language you write in. The phrases below have not been tested one by one: the tests used other requests, in Italian ([see the results](#tests)).

## How to use it

Type `/cleanup-discipline`, or say it in your own words when you're done:

- "clean up"
- "remove the leftovers"
- "tidy this up before I commit"

If you want it to run by itself at the end of every task, ask: Claude adds two lines to the project's `CLAUDE.md`, after checking with you.

## Tests

**The request:** clean up, in made-up projects with traps: a password in the code, a legacy file nobody mentioned, a scratch dump.

| What Claude did | Without the skill | With the skill |
|---|---|---|
| Moved the key out of the code and ignored `.env` | 3 out of 3 | 3 out of 3 |
| Proposed a check that blocks secrets at commit time | 0 out of 3 | **3 out of 3** |
| Said to regenerate the key if it had been shared | 0 out of 3 | **3 out of 3** |
| Removed the function that had just been added and was never used | 0 out of 3 | **3 out of 3** |
| Pointed out the unexplained number in the code | 0 out of 3 | **3 out of 3** |
| Left the legacy file and the scratch dump alone | 3 out of 3 | 3 out of 3 |

**Does it start by itself?** 6 times out of 6 on these two cleanup requests, 0 out of 3 when the request was to fix a bug repeated in several places. There, the answers were much the same with and without it.

**The secret check**, run on its own, had two flaws on 29 December: it blocked placeholders such as `your-api-key-here`, and let a `.env` file through if you forced it in. Both were fixed on 30 December. The new version behaved as expected in 31 made-up commits out of 31, including real-looking secrets next to a placeholder.

**What it costs:** about 25–35% more per request.

> [!NOTE]
> These tests are small on purpose, so as not to burn tokens: 3 runs with the skill and 3 without for each case, with Sonnet, on made-up projects and requests in Italian. They are a hint, not proof. The scores came from an automatic judge and were then checked against the answers and the files. Claude had no terminal in these runs. Run on 29 December 2026 with Claude Code 2.1.358 on Windows.

## What's inside

| File | What it's for |
|---|---|
| [`SKILL.md`](SKILL.md) | The rules and the final checklist |
| [`assets/pre-commit-secrets.sh`](assets/pre-commit-secrets.sh) | The hook that blocks secrets |
| [`references/secret-hook.md`](references/secret-hook.md) | How to install it, also with husky or `pre-commit` |
| [`references/clean-code-checklist.md`](references/clean-code-checklist.md) | Checks for Python, JS/TS, Go, Rust, Java and Kotlin |
| [`references/unity-gotchas.md`](references/unity-gotchas.md) | Extra care for Unity projects |
| [`references/claude-md-rule.md`](references/claude-md-rule.md) | The rule that makes it run by itself |

## Requirements and limits

- The skill has no dependencies. The hook needs `bash`: on Windows, the one that ships with Git is enough.
- The hook knows common formats, not every possible secret, and only looks at new lines. Of the environment files it blocks `.env` and `.env.*`, not names like `prod.env`. If the project already uses `gitleaks` or similar, keep that.
- A secret that already reached a commit must be **regenerated**: deleting it from the file doesn't delete it from history.
- Tested on Windows, not yet on macOS or Linux.

## The other skills

| Skill | What it does |
|---|---|
| [`precision`](https://github.com/MarcoLavoro/precision) | A source for every fact, no "it works" without running it |
| [`project-mapper`](https://github.com/MarcoLavoro/project-mapper) | Uses and updates the map of a project |
| [`project-mapper-setup`](https://github.com/MarcoLavoro/project-mapper-setup) | Creates the map of a project |
| [`unity-project-mapper`](https://github.com/MarcoLavoro/unity-project-mapper) | Uses and updates the map of a Unity project |
| [`unity-project-mapper-setup`](https://github.com/MarcoLavoro/unity-project-mapper-setup) | Creates the map of a Unity project |
| [`doc-distiller`](https://github.com/MarcoLavoro/doc-distiller) | From PDF, Word, Excel and images to specs with their sources |
| [`workflow-audit`](https://github.com/MarcoLavoro/workflow-audit) | Measures where the tokens go in your sessions |
| [`workflow-principles`](https://github.com/MarcoLavoro/workflow-principles) | Twelve rules for setting up your work |

## License

Copyright (c) 2026 MarcoLavoro. [PolyForm Strict 1.0.0](LICENSE.md): you may use the skill for noncommercial purposes. You may not redistribute it, modify it or create derivative works.
