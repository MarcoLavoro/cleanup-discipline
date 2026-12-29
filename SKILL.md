---
name: cleanup-discipline
description: End-of-task clean code - on the touched files only (modified and new) removes magic numbers, dead code, scratch or misplaced files, useless comments, and checks that no hardcoded secrets are left. Use when CLOSING a piece of code or before committing, on "clean up" / "clean code" / "remove the leftovers" / "before I commit", «pulisci» / «togli i residui» / «prima di committare», or when invoked with /cleanup-discipline. Not in the middle of an implementation.
---

# Cleanup-discipline — leave the code cleaner than you found it

Clutter goes unnoticed at first and is paid for later. This skill is a **closing phase**: it runs at the end of the task, on the touched files only, so that no cruft slips into a commit.

**Language:** answer in the user's language.

## Scope: only the touched files (not the whole repo)

The token cost depends on **what you read**: re-reading the whole codebase is waste, and refactoring files the task never touched widens the commit without anyone asking for it. Get the list like this:

| Situation | List of the task's files |
|---|---|
| Work not committed yet | `git status --porcelain --untracked-files=all` |
| Work already committed on the branch (empty status) | `git diff --name-only $(git merge-base HEAD <base>)..HEAD`, where `<base>` is the branch the work started from (`main`, `master`, `develop`: look at `git branch`; if in doubt, ask) |
| Project without git | the files you created or modified in this session; if you don't know them ask the user, don't fall back on "the whole project" |

`--untracked-files=all` matters: without it, git sums up a new folder in a single line (`?? export/`) and the files inside it, exactly the scratch and temporary files created during the task, don't show up. `git diff --name-only` alone isn't enough for the same reason: it doesn't list new files.

## What to check (using judgement)

1. **Magic numbers / magic strings** → named constant; config in one place only, not scattered.
2. **Dead code** → unused imports, variables, functions, branches and files: gone. Remove what is left of cloned or replaced code.
3. **Files in the right place** → no scratch/temp/build output in the repo; consistent naming. The `??` files in the list are the first suspects: either they're needed (and must be added) or they're leftovers (and must go). Before deleting one you didn't create, ask.
4. **A single source of truth** for each piece of data/config; everything else refers to it, doesn't duplicate it.
5. **Comments** → explain the *why*, not the obvious; no commented-out code left behind.
6. The language's **linter/formatter** clean, if the project has them (it's the first step, not the last).

## Fix it in the same pass you discover it

When you recognize a **class** of defect (not a single occurrence), either do the mechanical pass over all occurrences right away, or open a tracked task. A count of remaining occurrences written in a document **is not a plan**: the gotcha stays latent and comes back.

Rule of thumb: if you're about to write "the pattern is still present in ~N files", that's the moment for the pass, not for the note.

## Secrets → a hook, not just this skill

Finding hardcoded secrets (`sk-…`, `AKIA…`, `-----BEGIN … PRIVATE KEY-----`) is **mechanical** work: a regex does it deterministically, at zero tokens, and can't forget, while a judgement check can miss one. If the project has no secret check yet, offer the user the ready-made hook in `assets/pre-commit-secrets.sh` (installation in `references/secret-hook.md`). This skill remains the second check, by eye, on the touched files. A secret that already ended up in a commit must be **regenerated**: removing it from the file doesn't remove it from history.

## Closing checklist

- [ ] No magic numbers; named constants.
- [ ] No dead code or leftovers; no scratch files (no unwanted `??`).
- [ ] No secrets in the code (only `.env.example` goes to third parties).
- [ ] Files in the right folders, consistent naming; no duplication introduced.
- [ ] Linter/formatter/type-check green; tests green.
- [ ] Commit message in the project's convention (look at `git log`); if there isn't one, conventional commit.

## What to open, and when

| Situation | File |
|---|---|
| Unity project | `references/unity-gotchas.md` |
| You need the per-language checklist (Python, JS/TS, Go, Rust, Java/Kotlin), how to find cruft, safe refactoring | `references/clean-code-checklist.md` |
| The project has no secret check, or the user asks for one | `references/secret-hook.md` + `assets/pre-commit-secrets.sh` |
| The user wants the cleanup to start by itself at the end of a task, or you are invoking the skill by hand for the second time in the same project | `references/claude-md-rule.md` |

## Compared with Claude Code's built-in commands

If available, `/simplify` reviews the changed code for reuse, simplification and efficiency, and `/code-review` looks for bugs in the diff: don't redo their work. This skill covers what they don't look at: untracked files left in the repo, secrets, misplaced files, classes of defect to clear out, project conventions.
