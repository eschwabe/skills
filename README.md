# skills

My personal set of skills for AI coding tools. It installs as a plugin in Claude Code, OpenCode, Pi and Antigravity.

## Install

Each tool installs this repo with its own plugin or package command. There is nothing to clone.

### Claude Code

```bash
claude plugin marketplace add eschwabe/skills
claude plugin install eschwabe@eschwabe-skills
```

To update:

```bash
claude plugin marketplace update eschwabe-skills
claude plugin update eschwabe@eschwabe-skills
```

### OpenCode

This needs OpenCode 2 (2.0.4 or later).

```bash
opencode plugin add github:eschwabe/skills#main
```

It follows `main`, so updates arrive on their own. If you already have a skill with the same name, OpenCode keeps yours.

### Pi

```bash
pi install git:github.com/eschwabe/skills
```

To update, run `pi update --extensions`.

### Antigravity

```bash
agy plugin install https://github.com/eschwabe/skills
```

To update, run the same command again.

### If you used the old install script

`install.sh` is gone. Remove the links it made. Otherwise a skill can show up twice, and OpenCode keeps using the linked copy instead of the plugin's. Run this from your clone of this repo:

```bash
find ~/.claude/skills ~/.agents/skills -maxdepth 1 -type l -lname "$PWD/skills/*" -print -delete
```

It deletes only links into this clone, and prints each one.

## Code mode

In code mode, the agent writes a script that makes several tool calls in one step. A plugin can't turn it on, so set it once on each machine.

| Tool | Code mode | To turn it on |
|---|---|---|
| Claude Code | Experimental, off by default | Add `"env": { "CLAUDE_CODE_EXPERIMENTAL_CODE_MODE": "1" }` to `~/.claude/settings.json` |
| OpenCode 2 | On by default | Nothing to do |
| Pi | Turns on by itself only for MCP servers | Add `"defaultTools": ["+codemode"]` to `~/.pi/agent/settings.json` |
| Antigravity | Not built in | Not available |

In Claude Code, it works only in interactive terminal sessions. You can resume a code mode session only with code mode on. [Anthropic's guide](https://code.claude.com/docs/en/code-mode) lists the current limits.

## Skills

"On request" skills run only when you ask for them by name. "Automatic" skills can also be picked by the agent when the task fits.

| Skill | Runs | Use it to |
|---|---|---|
| [architect](skills/architect/SKILL.md) | On request | Sketch two designs and pick one before writing code |
| [blast-radius](skills/blast-radius/SKILL.md) | On request | Find what a change could break elsewhere, and prove the key safety claim |
| [diagnosing-bugs](skills/diagnosing-bugs/SKILL.md) | Automatic | Reproduce a hard bug reliably, then find and fix the cause |
| [grilling](skills/grilling/SKILL.md) | Automatic | Get interviewed about a plan until every decision is settled |
| [handoff](skills/handoff/SKILL.md) | On request | Summarize a session so another agent can continue it |
| [pr](skills/pr/SKILL.md) | Automatic | Write a PR description with a visual summary, evidence and merge risk |
| [refine-pr-review](skills/refine-pr-review/SKILL.md) | On request | Settle the review comments on your PR one by one, and draft the replies |
| [retro](skills/retro/SKILL.md) | On request | Turn a session's mistakes into better checks and instructions |
| [self-review](skills/self-review/SKILL.md) | On request | Have a fresh agent review your change before you open a PR |
| [tdd](skills/tdd/SKILL.md) | Automatic | Build one failing test at a time |
| [unslop](skills/unslop/SKILL.md) | On request | Remove AI-sounding patterns from writing |
| [writing-for-agents](skills/writing-for-agents/SKILL.md) | Automatic | Write skills and `AGENTS.md` files that agents follow |

To run one by name, type `/eschwabe:grilling` in Claude Code or Antigravity, `@grilling` in OpenCode, or `/skill:grilling` in Pi.

To make a skill on request only, set `disable-model-invocation: true` at the top of its `SKILL.md`. Remove the line to make it automatic.

## Sources

Copied on 2026-12-28, or on the date shown, and edited to work on their own in any tool. All sources are MIT licensed, and their notices are in [LICENSES](LICENSES).

- [mattpocock/skills](https://github.com/mattpocock/skills) at `558baad`: diagnosing-bugs, grilling, handoff, pr, retro, tdd, writing-for-agents
- [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack) at `515153c`: architect, blast-radius, unslop
- [humanlayer/skills](https://github.com/humanlayer/skills): part of pr, by way of mattpocock/skills
- [eai-org/agent-toolkit](https://github.com/eai-org/agent-toolkit) at `0336131`, on 2026-12-30: refine-pr-review and self-review, both heavily shortened, and one rule in handoff

## Checks

CI runs `scripts/check.sh` on every pull request. It lints the shell script, checks each skill's header, and checks that the plugin files are valid and cover every skill. To run it yourself, install [ShellCheck](https://www.shellcheck.net), [yq](https://github.com/mikefarah/yq), [jq](https://jqlang.org) and [Node.js](https://nodejs.org).

## License

[MIT](LICENSE). Skills copied from other projects keep their own MIT notices, in [LICENSES](LICENSES).
