# Cleanup rule in the project's CLAUDE.md

For the cleanup to start **by itself at the end of a task** you need an always-on reminder in CLAUDE.md: two lines, almost no context cost. A skill someone has to remember to invoke is worth less than a line that is always there.

0. `Grep` for the sentinel `<!-- cleanup-rules:start -->` in `<ProjectRoot>/CLAUDE.md`. Found → the rule is already there, in whatever language: stop here.
1. The target CLAUDE.md is **always the current project's**: `<ProjectRoot>/CLAUDE.md`. Don't write to the user's global CLAUDE.md (`~/.claude/CLAUDE.md`): the rule would apply to every project without anyone having decided it.
2. If the file doesn't exist, offer to create it (if the project uses this repo's templates, start from `templates/GENERIC/CLAUDE.md` or `templates/UNITY/CLAUDE.md`).
3. Ask, in the user's language: *"Shall I add the cleanup rule to CLAUDE.md so it runs at the end of every task?"* If yes, **append** at the end the block in the language CLAUDE.md is written in (sentinels always identical). For a language other than these two, translate the English one.

English:

```markdown
<!-- cleanup-rules:start -->
## Cleanup (`cleanup-discipline` skill)
- At the end of a task, before committing: run `/cleanup-discipline` on the touched files only (`git status --porcelain --untracked-files=all`).
- No magic numbers, no dead code, no misplaced files; comment the why. Secrets never hardcoded (only `.env.example`).
<!-- cleanup-rules:end -->
```

Italian:

```markdown
<!-- cleanup-rules:start -->
## Pulizia (skill `cleanup-discipline`)
- A fine task, prima di committare: esegui `/cleanup-discipline` sui soli file toccati (`git status --porcelain --untracked-files=all`).
- No magic-number, no codice morto, no file fuori posto; commenta il perché. Segreti mai hardcoded (solo `.env.example`).
<!-- cleanup-rules:end -->
```

The sentinel prevents duplicates: on the next run step 0 finds it and stops. To change the rule, edit **between** the sentinels, don't add a second block.
