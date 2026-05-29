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

A library of skills auto-discovered by Copilot CLI based on their `description` frontmatter, plus a `using-superpowers` meta-skill that establishes the "check for a skill before responding" discipline.

> **Heads-up (v1.0.55):** Copilot CLI ships with a hooks system in its config schema but does **not** fire hooks at runtime yet. The plugin's `hooks/hooks.json` is wired up and ready for when hook execution lands. Until then, see [Manual bootstrap](#manual-bootstrap) below to wire the discipline into your sessions via `AGENTS.md`.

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

Copilot CLI auto-discovers skills by reading the `description` frontmatter of each `skills/<name>/SKILL.md`. The model surfaces a matching skill (via the `skill` tool) when its description matches the request — so the trigger condition in each `description` field is what makes a skill fire.

## Manual bootstrap

Until Copilot CLI fires `sessionStart` hooks, drop the discipline into your sessions one of two ways:

**Per-repo** — add to your project's `AGENTS.md` (or `.github/copilot-instructions.md`):

```markdown
## Skills discipline (superpowers-copilot-cli)

Before responding to any message — including clarifying questions — check whether an
installed skill matches the task and invoke it via the `skill` tool. Even a 1% chance
that a skill applies is enough to invoke it. If the invoked skill turns out to be
wrong, you don't have to use it. See the `using-superpowers` skill for the full rule.
```

**Per-machine** — point Copilot at a directory of shared instruction files via the env var:

```bash
export COPILOT_CUSTOM_INSTRUCTIONS_DIRS="$HOME/.copilot-instructions"
# put the snippet above in $HOME/.copilot-instructions/superpowers.md
```

Either way, the snippet primes Copilot to invoke `using-superpowers` before the first turn, which then pulls in the full discipline.

## Credits

Adapted from [`obra/superpowers`](https://github.com/obra/superpowers) v5.1.0 (MIT). See [UPSTREAM.md](./UPSTREAM.md) for the source commit and the adaptation rules that translate Claude Code idioms to Copilot CLI.

## License

MIT
