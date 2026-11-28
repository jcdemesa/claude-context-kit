# claude-context-kit

Standard Claude context for every new project: a lean `CLAUDE.md`, a decision log, and a linter that keeps them honest.

## Start a project

Clone the kit once, then bootstrap *into* each project. (Don't use it as a GitHub "template repository": that would copy the kit's own scripts and README into every project.)

```bash
git clone git@github.com:<you>/claude-context-kit.git ~/dev/claude-context-kit   # once
cd /path/to/project
~/dev/claude-context-kit/bootstrap.sh --stack python
```

Update the kit later with `git -C ~/dev/claude-context-kit pull`.

Options: `--name`, `--description`, `--stack <name|none>`, `--force` (overwrite existing files), `--yes` (no prompts).

## New machine (once)

```bash
./user/install.sh      # installs personal defaults to ~/.claude/CLAUDE.md
```

## After bootstrapping

1. Fill the `TODO`s in `CLAUDE.md`. Keep it under ~80 lines.
2. Run `~/dev/claude-context-kit/check-context.sh .` (also wire it into a pre-commit hook or CI).
3. Add a line to CLAUDE.md only when Claude gets something wrong. Delete lines it already gets right.

## What lands in a project

| File | Purpose |
|---|---|
| `CLAUDE.md` | Always loaded. Commands, non-obvious conventions, gotchas, don'ts. |
| `docs/architecture.md` | Loaded on demand via `@` import. System shape. |
| `docs/decisions.md` | Append-only log: Context / Decision / Rejected / Revisit if. |
| `docs/status.md` | Current focus and next steps. |
| `.claude/settings.json` | Baseline permissions (stack overlay supplies its own). |
| `.claude/rules/` | Path-scoped rules, added as needed. |
| `CLAUDE.local.md.example` | Personal notes template; `CLAUDE.local.md` is gitignored. |

## Layout of this repo

```
bootstrap.sh        copy template/ into a project, fill placeholders
check-context.sh    lint CLAUDE.md length, headings, @imports, decisions format
template/           files copied into every project ({{NAME}}, {{DESCRIPTION}}, ...)
stacks/<stack>/     commands.md, gotchas.md, settings.json for that stack
user/               personal defaults + installer for ~/.claude/CLAUDE.md
VERSION             stamped into each project's CLAUDE.md as <!-- kit: vX -->
```

## Add a stack

Create `stacks/<name>/` with `commands.md` and `gotchas.md` (bullet lines that fill the `Commands` and `Gotchas` sections) and optionally `settings.json`. Then `bootstrap.sh --stack <name>`.

## Versioning

Bump `VERSION` and tag (`git tag v0.2.0`) when you change the kit. A project's `<!-- kit: vX -->` stamp shows which version it was created from.
