# superpowers-copilot-cli

A GitHub Copilot CLI plugin that ports the workflow discipline and skill collection from Anthropic's [`superpowers`](https://github.com/obra/superpowers) plugin (Claude Code) to Copilot CLI.

Brings: a `sessionStart` bootstrap that teaches Copilot to look for a relevant skill before responding, plus a starter library of skills covering brainstorming, planning, TDD, debugging, code review, and verification.

## Install

```bash
# From local clone (development)
copilot plugin install /path/to/superpowers-copilot-cli

# From GitHub (once published)
copilot plugin install jonathan-aulson/superpowers-copilot-cli
```

Verify:

```bash
copilot plugin list
```

## What you get

A library of skills auto-discovered by Copilot CLI based on their `description` frontmatter, plus a `using-superpowers` meta-skill that establishes the "check for a skill before responding" discipline.

> **Heads-up (v1.0.55):** Two documented Copilot CLI surfaces are not yet wired up at runtime: (1) the `hooks` system in the config schema (no event fires), and (2) the `COPILOT_CUSTOM_INSTRUCTIONS_DIRS` env var (it registers paths but doesn't inject file content — verified via token-count diffs). Until those land, the working path is a per-repo `AGENTS.md`. The `scripts/init-superpowers.sh` script automates that — see [Per-repo bootstrap](#per-repo-bootstrap) below.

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

## Per-repo bootstrap

Run this once in each repo where you want the discipline:

```bash
cd /path/to/your/repo
/path/to/superpowers-copilot-cli/scripts/init-superpowers.sh
```

Invoke the script directly (no `bash` prefix). The shebang is `#!/bin/bash` so it works in both regular shells and inside Copilot CLI sessions — important because Copilot's snap-confined PATH puts `/snap/copilot-cli/<rev>/bin/bash` first, and that binary is permission-denied from a child process; an absolute shebang path bypasses the PATH lookup entirely.

**Inside Copilot CLI sessions, use the absolute path — not `~`.** The snap redirects `$HOME` to `~/snap/copilot-cli/<rev>/`, so `~/projects/...` resolves to a path that doesn't exist. Files in your real home are still readable; just spell them out:

```bash
/home/<you>/projects/superpowers-copilot-cli/scripts/init-superpowers.sh
```

In a regular terminal (outside Copilot CLI), `~/projects/...` works fine.

If you've copied the script content into a different file with a `#!/usr/bin/env bash` shebang, invoke it via `/usr/bin/bash <path>` to dodge the same PATH issue.

What it does:

- Locates the repo root via `git rev-parse --show-toplevel` (falls back to cwd if not a git repo).
- Writes a small sentinel-delimited block at the bottom of the repo's `AGENTS.md` (creates the file if missing). The block tells Copilot to invoke a matching skill before each response, with a short skill-priority cheat sheet.
- Idempotent: re-running updates the managed block in place. Any other content in your `AGENTS.md` is preserved untouched. The block is delimited by `<!-- BEGIN superpowers-copilot-cli bootstrap -->` / `<!-- END … -->` so it's easy to find or remove.

Why per-repo and not global: as of Copilot CLI v1.0.55, the AGENTS.md picked up automatically at the repo root is the only auto-loaded instructions surface that actually injects content into the model context. `COPILOT_CUSTOM_INSTRUCTIONS_DIRS` and `hooks/hooks.json` are documented but the runtime doesn't honor them yet — see [UPSTREAM.md](./UPSTREAM.md) for the empirical evidence.

### Tip: one-line alias

Add to your `~/.bashrc` (or shell rc):

```bash
alias sp-init='/path/to/superpowers-copilot-cli/scripts/init-superpowers.sh'
```

Then in any new repo: `cd ~/projects/new-thing && sp-init`. Done.

## Credits

Adapted from [`obra/superpowers`](https://github.com/obra/superpowers) v5.1.0 (MIT). See [UPSTREAM.md](./UPSTREAM.md) for the source commit and the adaptation rules that translate Claude Code idioms to Copilot CLI.

## License

MIT
