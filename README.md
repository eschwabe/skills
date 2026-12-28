# skills

My personal set of skills for AI coding tools: Claude Code, OpenCode, Pi and anything else that reads `SKILL.md` files.

## Install

```bash
git clone https://github.com/eschwabe/skills.git
cd skills
./install.sh
```

The script links each skill into `~/.claude/skills` (Claude Code, OpenCode) and `~/.agents/skills` (Pi, OpenCode). To use another folder, pass it: `./install.sh ~/some/skills`. It never replaces a skill that is already there.

To update, run `git pull`. Run `./install.sh` again only when a skill is added.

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
| [retro](skills/retro/SKILL.md) | On request | Turn a session's mistakes into better checks and instructions |
| [tdd](skills/tdd/SKILL.md) | Automatic | Build one failing test at a time |
| [unslop](skills/unslop/SKILL.md) | On request | Remove AI-sounding patterns from writing |
| [writing-for-agents](skills/writing-for-agents/SKILL.md) | Automatic | Write skills and `AGENTS.md` files that agents follow |

To run one by name, type `/grilling` in Claude Code or OpenCode 1, `@grilling` in OpenCode 2, or `/skill:grilling` in Pi.

To make a skill on request only, set `disable-model-invocation: true` at the top of its `SKILL.md`. Remove the line to make it automatic. OpenCode 1 ignores this setting, so there the agent can pick any skill.

## Sources

Copied on 2026-12-28 and edited to work on their own in any tool. All sources are MIT licensed, and their notices are in [LICENSES](LICENSES).

- [mattpocock/skills](https://github.com/mattpocock/skills) at `558baad`: diagnosing-bugs, grilling, handoff, pr, retro, tdd, writing-for-agents
- [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack) at `515153c`: architect, blast-radius, unslop
- [humanlayer/skills](https://github.com/humanlayer/skills): part of pr, by way of mattpocock/skills

## Checks

CI runs `scripts/check.sh` on every pull request. It lints the shell scripts, checks each skill's header, and tries `install.sh` in a temporary folder. To run it yourself, install [ShellCheck](https://www.shellcheck.net) and [yq](https://github.com/mikefarah/yq).

## License

[MIT](LICENSE). Skills copied from other projects keep their own MIT notices, in [LICENSES](LICENSES).
