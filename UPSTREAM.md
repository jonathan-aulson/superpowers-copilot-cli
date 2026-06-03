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

- `using-superpowers` — its body is the source of truth for two derived files: `hooks/hooks.json` (forward-compatible; sessionStart prompt hook for when Copilot CLI starts firing hooks) and `~/.copilot-instructions/superpowers-bootstrap.md` (live today, loaded into every session via `COPILOT_CUSTOM_INSTRUCTIONS_DIRS`). `scripts/sync-bootstrap.sh` regenerates both from the SKILL.md body; run it after any edit. Users opt into the live global path by running `scripts/install-global-bootstrap.sh` once; the hooks.json copy is just staged for the platform to catch up.
- `using-git-worktrees` — Copilot CLI does not have a worktree-management tool; the adapted skill drops the EnterWorktree tool reference and falls back to `git worktree` commands.
- `dispatching-parallel-agents` — Copilot CLI's parallel-tool model differs; adapted to focus on "issue multiple independent tool calls in one turn" rather than spawning separate subagents.

## Re-syncing with upstream

When upstream releases a new version, re-port by diffing `~/.claude/plugins/cache/claude-plugins-official/superpowers/<new>/skills/<name>/SKILL.md` against this repo's version, applying the rules above to any new content, and bumping `version` in `plugin.json`.
