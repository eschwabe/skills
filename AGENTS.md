# AGENTS.md

Guidance for coding agents working in this repository.

## Overview

A personal set of skills for AI coding tools. Each folder in `skills/` is one skill: a `SKILL.md` and any files it uses. The repo is also a plugin, so each tool installs it directly from GitHub:

- Claude Code: `.claude-plugin/plugin.json`, listed by `.claude-plugin/marketplace.json`
- OpenCode 2: `.opencode/plugins/eschwabe-skills.js`, the `main` of `package.json`. The root `index.js` only points to it, for loading a local clone.
- Pi: the `pi` key in `package.json`
- Antigravity: `.antigravity-plugin/plugin.json`

Each tool's files go in its own folder, except entry points that must be at the root.

Every tool loads everything in `skills/`, so a new skill needs no manifest change.

## Checks

```sh
scripts/check.sh    # needs shellcheck, yq, jq and node
```

CI runs this on every pull request. It lints the shell script, checks each skill's header, and checks that the plugin files are valid and cover every skill. It doesn't run the tools themselves, so try an install after changing a manifest or the OpenCode plugin. It also doesn't check that a skill's instructions work, so try a changed skill on a real task.

## Conventions

- `name` in a `SKILL.md` header must match its folder. `description` tells an agent when to use the skill.
- A new skill needs a row in the README's table.
- Skills must work in any tool. Don't name a tool-specific command without a fallback.
- Set `disable-model-invocation: true` for a skill that should run only when asked for by name.
- For a skill copied from another project, keep its notice in `LICENSES/`, point the `license` header at it, and add it to the README's sources.

The Claude and Antigravity manifests leave out `version` on purpose. Without it, Claude Code treats every commit as an update.

Keep header values in `SKILL.md` on one line. The OpenCode plugin reads them without a YAML parser.

Changes to `main` go through a pull request.
