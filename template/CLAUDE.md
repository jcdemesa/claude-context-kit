<!-- kit: v{{KIT_VERSION}} -->
# {{NAME}}
{{DESCRIPTION}}

## Commands
{{STACK_COMMANDS}}

## Conventions
<!-- Only non-obvious ones. Add a line when Claude gets something wrong; delete lines it already gets right. -->
- TODO

## Gotchas
{{STACK_GOTCHAS}}

## Don't
- Never commit secrets or `.env` files
- Never edit generated files by hand

## Workflow
- Before proposing an alternative to an existing approach, check @docs/decisions.md
- When we make an architectural decision, append it to `docs/decisions.md` before finishing the task
- Update `docs/status.md` at the end of a session if focus or next steps changed

## Read when relevant
- System shape and key modules: @docs/architecture.md
