# Upstream

This plugin is an adapted port of the [`superpowers`](https://github.com/obra/superpowers) plugin for Claude Code.

- **Upstream**: https://github.com/obra/superpowers
- **Upstream version ported**: 5.1.0
- **License**: MIT (preserved)

## Adaptation rules

Apply these find-and-replace transformations uniformly when porting any skill from upstream `skills/<name>/SKILL.md` to this repo. Behavior-shaping content (`<HARD-GATE>`, `<EXTREMELY-IMPORTANT>`, red-flags tables, DOT flowcharts) is kept verbatim.

| Upstream (Claude Code) | Replace with (Copilot CLI) |
|---|---|
| "Use the `Skill` tool to invoke X" / "invoke the X skill via the Skill tool" | "Reference the X skill — Copilot will surface it from its description" |
| `TodoWrite`, `TaskCreate`, `TaskUpdate`, `TaskList` | Copilot CLI's `todos` tool (verify exact tool name when porting) |
| `EnterPlanMode` / `ExitPlanMode` / "plan mode" | "Write the plan to `docs/superpowers/plans/<file>.md` and pause for user review" |
| `AskUserQuestion` (structured picker with `options`/`header`) | Plain conversational question, one at a time |
| `subagent_type=Explore` / `subagent_type=Plan` / generic subagent calls | Drop the subagent step or replace with "use a focused tool-using turn" — Copilot CLI's subagent model is not 1:1 |
| Hooks configured via `.claude/settings.json` | Plugin `hooks/hooks.json` |
| `~/.claude/` paths | `~/.copilot/` paths |
| `CLAUDE.md` | `AGENTS.md` or `.github/copilot-instructions.md` |
| References to "Claude Code" / "Claude" as the runtime | "Copilot CLI" / "Copilot" |

## Per-skill notes

Skills that need more than mechanical adaptation get a comment block at the top of their adapted SKILL.md (`<!-- adaptation-notes: ... -->`). Examples:

- `using-superpowers` — its body is the source of truth for `hooks/hooks.json`. Use `scripts/sync-bootstrap.sh` after any edit. **Two platform gaps in v1.0.55** keep this from auto-loading at session start:
  1. **Hooks don't fire.** `hooks/hooks.json` is documented (`copilot help config` lists `hooks` and `disableAllHooks` keys; the reference docs describe `sessionStart`, `userPromptSubmitted`, `preToolUse`, `postToolUse`, `agentStop` events with `command`, `http`, and `prompt` hook types) but the runtime executes none of them. Plugin-bundled hooks, user-level `~/.copilot/hooks.json`, inline `~/.copilot/config.json` with `{"hooks": …}`, and repo-level `.github/hooks/sessionStart.json` are all silent. Confirmed across both `prompt` and `command` types, with and without `--experimental`.
  2. **`COPILOT_CUSTOM_INSTRUCTIONS_DIRS` doesn't inject content.** The env var is documented (`copilot help environment`) as "comma-separated list of additional directories to search for custom instructions files (in addition to git root and current working directory)." Copilot CLI does register the path of each AGENTS.md it finds in those dirs (it can name them in responses) but it does NOT load the file body into the model context. Verified by token-count diffs: a session with AGENTS.md in cwd uses ~20.7k tokens (body loaded; directives followed); the same file reachable only via the env var uses ~18.9k tokens (~1.8k smaller = file size; directives ignored). The repo-local AGENTS.md (git root or cwd) is the only auto-loaded instructions surface that actually injects content today.

  The skill itself remains discovered and invokable; only the auto-injection of the discipline at session start is blocked. `scripts/init-superpowers.sh` works around gap 2 by writing the bootstrap snippet into each repo's `AGENTS.md`. When either gap closes upstream, re-evaluate.
- `using-git-worktrees` — Copilot CLI does not have a worktree-management tool; the adapted skill drops the EnterWorktree tool reference and falls back to `git worktree` commands.
- `dispatching-parallel-agents` — Copilot CLI's parallel-tool model differs; adapted to focus on "issue multiple independent tool calls in one turn" rather than spawning separate subagents.

## Re-syncing with upstream

When upstream releases a new version, re-port by diffing `~/.claude/plugins/cache/claude-plugins-official/superpowers/<new>/skills/<name>/SKILL.md` against this repo's version, applying the rules above to any new content, and bumping `version` in `plugin.json`.
