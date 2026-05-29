#!/usr/bin/env bash
# Regenerates hooks/hooks.json from skills/using-superpowers/SKILL.md.
# The sessionStart prompt hook must carry the body of the SKILL.md verbatim
# so Copilot CLI injects the discipline at every session start.
#
# Run this after any edit to skills/using-superpowers/SKILL.md.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL="$ROOT/skills/using-superpowers/SKILL.md"
HOOKS="$ROOT/hooks/hooks.json"

if [[ ! -f "$SKILL" ]]; then
  echo "error: $SKILL not found" >&2
  exit 1
fi

python3 - "$SKILL" "$HOOKS" <<'PY'
import json, re, sys
skill_path, hooks_path = sys.argv[1], sys.argv[2]
text = open(skill_path, encoding="utf-8").read()
# Strip YAML frontmatter between the first two `---` lines.
m = re.match(r"^---\n.*?\n---\n", text, re.DOTALL)
body = text[m.end():] if m else text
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
PY
