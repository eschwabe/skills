# AGENTS.md

Guidance for coding agents working in this repository.

## Overview

A personal set of skills for AI coding tools. Each folder in `skills/` is one skill: a `SKILL.md` and any files it uses. `install.sh` links them into the folders that Claude Code, OpenCode and Pi read.

## Checks

```sh
scripts/check.sh    # needs shellcheck and yq
```

CI runs this on every pull request. It lints the shell scripts, checks each skill's header, and tries `install.sh` in a temporary folder. It doesn't check that a skill's instructions work, so try a changed skill on a real task.

## Conventions

- `name` in a `SKILL.md` header must match its folder. `description` tells an agent when to use the skill.
- A new skill needs a row in the README's table.
- Skills must work in any tool. Don't name a tool-specific command without a fallback.
- Set `disable-model-invocation: true` for a skill that should run only when asked for by name.
- For a skill copied from another project, keep its notice in `LICENSES/`, point the `license` header at it, and add it to the README's sources.

Installed skills are links to this folder, so an edit takes effect right away for anyone who ran `install.sh` from it.

Changes to `main` go through a pull request.
