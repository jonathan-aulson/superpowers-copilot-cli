# superpowers-copilot-cli

A GitHub Copilot CLI plugin that ports the workflow discipline and skill collection from Anthropic's [`superpowers`](https://github.com/obra/superpowers) plugin (Claude Code) to Copilot CLI.

Brings: a `sessionStart` bootstrap that teaches Copilot to look for a relevant skill before responding, plus a starter library of skills covering brainstorming, planning, TDD, debugging, code review, and verification.

## Install

```bash
# From local clone (development)
copilot plugin install /path/to/superpowers-copilot-cli

# From GitHub (once published)
copilot plugin install AustiNight/superpowers-copilot-cli
```

Verify:

```bash
copilot plugin list
```

## What you get

Every Copilot CLI session starts with the `using-superpowers` meta-skill injected as system context, establishing the "check for a skill before responding" discipline.

Skills available (v0.1.0):

- **using-superpowers** — bootstrap discipline (auto-loaded at session start)
- **brainstorming** — pre-implementation design dialogue (hard-gate against premature coding)
- **writing-plans** — turn an approved design into a step-by-step implementation plan
- **executing-plans** — work through a saved plan task-by-task with checkpoints
- **subagent-driven-development** — coordinate independent tasks across focused turns
- **test-driven-development** — RED → GREEN → refactor; delete code written before its test
- **systematic-debugging** — root-cause investigation before any fix
- **verification-before-completion** — no "done" without running a verification command
- **requesting-code-review** — get rigorous review before merging
- **receiving-code-review** — technical rigor when applying feedback
- **writing-skills** — author new skills that plug into this framework
- **using-git-worktrees** — isolate feature work from your current workspace
- **dispatching-parallel-agents** — fan out 2+ truly independent tasks
- **finishing-a-development-branch** — structured options for merge / PR / cleanup

## How skills are triggered

Copilot CLI auto-discovers skills by reading the `description` frontmatter of each `skills/<name>/SKILL.md`. The `using-superpowers` bootstrap (injected at every session start) tells Copilot to surface and follow the matching skill before responding.

## Credits

Adapted from [`obra/superpowers`](https://github.com/obra/superpowers) v5.1.0 (MIT). See [UPSTREAM.md](./UPSTREAM.md) for the source commit and the adaptation rules that translate Claude Code idioms to Copilot CLI.

## License

MIT
