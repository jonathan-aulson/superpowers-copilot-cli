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

- `using-superpowers` — its body is the source of truth for `hooks/hooks.json`. Use `scripts/sync-bootstrap.sh` after any edit. **Note:** as of Copilot CLI v1.0.55 the hooks system in the config schema is not yet executed at runtime, so `hooks/hooks.json` is wired and ready but does not fire today. Until then, users wire the discipline manually via `AGENTS.md` (see README). The skill itself is still discovered and invokable; only the auto-injection at session start is gated on hook support landing.
- `using-git-worktrees` — Copilot CLI does not have a worktree-management tool; the adapted skill drops the EnterWorktree tool reference and falls back to `git worktree` commands.
- `dispatching-parallel-agents` — Copilot CLI's parallel-tool model differs; adapted to focus on "issue multiple independent tool calls in one turn" rather than spawning separate subagents.

## Re-syncing with upstream

When upstream releases a new version, re-port by diffing `~/.claude/plugins/cache/claude-plugins-official/superpowers/<new>/skills/<name>/SKILL.md` against this repo's version, applying the rules above to any new content, and bumping `version` in `plugin.json`.
