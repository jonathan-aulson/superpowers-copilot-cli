#!/usr/bin/env bash
# Regenerates the using-superpowers bootstrap content into both:
#   - hooks/hooks.json  (forward-compatible — Copilot CLI v1.0.55 doesn't fire
#                        hooks yet, but the sessionStart prompt is staged for
#                        when it does)
#   - ~/.copilot-instructions/superpowers-bootstrap.md  (live today via
#     COPILOT_CUSTOM_INSTRUCTIONS_DIRS, regenerated only if the global
#     bootstrap was previously installed via scripts/install-global-bootstrap.sh)
#
# Run this after any edit to skills/using-superpowers/SKILL.md.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL="$ROOT/skills/using-superpowers/SKILL.md"
HOOKS="$ROOT/hooks/hooks.json"
GLOBAL_BOOTSTRAP="$HOME/.copilot-instructions/superpowers-bootstrap.md"

if [[ ! -f "$SKILL" ]]; then
  echo "error: $SKILL not found" >&2
  exit 1
fi

python3 - "$SKILL" "$HOOKS" "$GLOBAL_BOOTSTRAP" <<'PY'
import json, os, re, sys

skill_path, hooks_path, global_path = sys.argv[1], sys.argv[2], sys.argv[3]
text = open(skill_path, encoding="utf-8").read()
# Strip YAML frontmatter between the first two `---` lines.
m = re.match(r"^---\n.*?\n---\n", text, re.DOTALL)
body = text[m.end():] if m else text

# Always rewrite hooks.json (the forward-compat sessionStart prompt hook).
doc = {
    "version": 1,
    "hooks": {
        "sessionStart": [
            {"type": "prompt", "prompt": body}
        ]
    }
}
with open(hooks_path, "w", encoding="utf-8") as f:
    json.dump(doc, f, indent=2, ensure_ascii=False)
    f.write("\n")
print(f"Wrote {hooks_path}")

# Conditionally rewrite the global bootstrap file (only if previously installed).
if os.path.isdir(os.path.dirname(global_path)):
    with open(global_path, "w", encoding="utf-8") as f:
        f.write(body)
    print(f"Wrote {global_path}")
else:
    print(f"Skipped {global_path} (global bootstrap not installed; "
          f"run scripts/install-global-bootstrap.sh to enable)")
PY
