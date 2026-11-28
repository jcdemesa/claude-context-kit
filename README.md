# claude-context-kit

Standard Claude context for every new project: a lean `CLAUDE.md`, a decision log, and a linter that keeps them honest.

## Quick start

### One-time setup (once per computer)

Download the kit:

```bash
git clone https://github.com/jcdemesa/claude-context-kit.git ~/dev/claude-context-kit
```

Optional: install your personal defaults for every project (edit `user/CLAUDE.md` first):

```bash
~/dev/claude-context-kit/user/install.sh
```

### Every new project (3 steps)

**1. Go to your project folder** (an empty or existing one):

```bash
cd /path/to/your/project
```

**2. Run the kit:**

```bash
~/dev/claude-context-kit/bootstrap.sh --stack python
```

It asks for the project name and a one-line description (press Enter to accept the defaults), then creates the files. It never overwrites files that already exist.

**3. Fill in the blanks.** Open `CLAUDE.md` and replace the `TODO` lines, or start Claude Code in the folder and say:

> Fill in the TODOs in CLAUDE.md based on this project.

Then check it:

```bash
~/dev/claude-context-kit/check-context.sh .
```

That's it. Claude Code now reads `CLAUDE.md` automatically every session.

### Later

Get the latest kit improvements:

```bash
git -C ~/dev/claude-context-kit pull
```

Don't use this repo as a GitHub "template repository": that would copy the kit's own scripts and README into every project. Clone it once and run `bootstrap.sh` instead.

## Options

`bootstrap.sh [target-dir]` accepts: `--stack <name|none>`, `--name`, `--description`, `--force` (overwrite existing files), `--yes` (no prompts).

## Keeping it good

- Keep `CLAUDE.md` under ~80 lines (the checker fails at 100).
- Add a line only when Claude gets something wrong. Delete lines it already gets right.
- Log architectural decisions in `docs/decisions.md`. The `Rejected` line stops Claude from re-suggesting ruled-out options.
- Run `check-context.sh` in a pre-commit hook or CI.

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
