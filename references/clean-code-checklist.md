# Clean-code checklist (by language)

Companion to the `cleanup-discipline` skill. Load on demand. The rule that cuts across all of it:
**leave the code cleaner than you found it**, and let no cruft into a commit.

## Any language
- **Magic numbers/strings** → named constant; tuning values/config in one place only.
- **Dead code** → unused imports, variables, functions, branches and files: gone.
- **Secrets** → never hardcoded, never in the bundle/client, never committed; only `.env.example`. Check history too.
- **Duplication** → a single source of truth; everything else refers to it.
- **Naming** → states the intent; consistent with the rest of the file/module.
- **Comments** → explain the *why*, not the obvious; no commented-out code left behind.
- **Files in the right place** → no scratch/temporary tests in the repo; consistent structure.

## Python
- `ruff`/`flake8` + `black` (format) + `mypy`/`pyright` (types) clean.
- No `import *`; no unused imports; `__all__` if it's a library.
- No mutable default args (`def f(x=[])`); context managers for resources (`with`).
- Config through `pydantic-settings`/env, not scattered constants. `requirements`/`pyproject` in line with the code.

## JavaScript / TypeScript
- `eslint` + `prettier` clean; in TS no gratuitous `any`, no silent `@ts-ignore`.
- No leftover debug `console.log`; no unused imports (the linter finds them).
- State and config separate from rendering code; no secrets in the client bundle (they become public!).
- Consistent `package.json`; no unused dependencies (`depcheck`).

## Go
- `gofmt`/`goimports` + `go vet` + `golangci-lint` clean.
- Errors handled, not ignored (`_ =` only if intentional and commented); no `panic` for normal flow.
- No shared mutable globals; no generated code edited by hand (`*.gen.go`).

## Rust
- `cargo fmt` + `cargo clippy` without warnings.
- No `unwrap()`/`expect()` in production paths without a reason; `Result`/`?` for errors.
- `unsafe` only if necessary, with a comment on why the invariant holds.

## Java / Kotlin
- Formatter (google-java-format/ktlint) + linter clean; no wildcard imports.
- Resources closed (try-with-resources / `use`); no `null` where an `Optional`/nullable type is needed.
- No secrets in committed `application.properties`; external profiles/secrets.

## How to FIND cruft (not just avoid it)
- The language's linter/formatter = first step, always.
- Search for the markers: `TODO`, `FIXME`, `XXX`, `HACK`, `console.log`, `print(`, `debugger`.
- Search for secrets: key patterns (`sk-`, `AKIA`, `-----BEGIN ... PRIVATE KEY-----`), `gitleaks` if available.
- Suspicious files: `*.tmp`, `*.bak`, `scratch*`, `test_*` outside the tests folder, committed build output.
- Dead dependencies: the language's tool (`depcheck`, `cargo-udeps`, `go mod tidy`).

## Refactoring safely
- One change per commit, with a message that says *why*.
- Tests green **before** (baseline) and **after**; if there are no tests on that piece, add them before refactoring.
- Rename with the tool (IDE/LSP), not by hand, so no reference gets lost.
- No "opportunistic" refactoring mixed into a fix: separate the commits.

## Closing checklist
- [ ] Linter + formatter + type-check green.
- [ ] No magic numbers, dead code, secrets, scratch files.
- [ ] No duplication introduced; consistent naming.
- [ ] Tests green (baseline and after); commit message in the project's convention.
- [ ] Project memory updated if the change is architectural.
