#!/usr/bin/env bash
# One-time installer for the superpowers-copilot-cli global bootstrap.
#
# What this does:
#   1. Creates ~/.copilot-instructions/ (if missing).
#   2. Generates ~/.copilot-instructions/superpowers-bootstrap.md from this
#      plugin's skills/using-superpowers/SKILL.md (frontmatter stripped).
#   3. Appends a sentinel-delimited block to ~/.bashrc that exports
#      COPILOT_CUSTOM_INSTRUCTIONS_DIRS so Copilot CLI loads the bootstrap
#      automatically in every session.
#
# Idempotent: safe to re-run. Detects non-bash shells and competing exports
# and bails with a clear message rather than mangling your rc file.
#
# Why this exists: Copilot CLI v1.0.55 documents a sessionStart hook system
# but the runtime doesn't fire hooks yet. COPILOT_CUSTOM_INSTRUCTIONS_DIRS
# is the working production lever; this script wires it up once.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL="$ROOT/skills/using-superpowers/SKILL.md"
INSTR_DIR="$HOME/.copilot-instructions"
BOOTSTRAP="$INSTR_DIR/superpowers-bootstrap.md"
BASHRC="$HOME/.bashrc"
SENTINEL_START="# >>> superpowers-copilot-cli bootstrap >>>"
SENTINEL_END="# <<< superpowers-copilot-cli bootstrap <<<"

# --- Preflight checks -------------------------------------------------------

if [[ ! -f "$SKILL" ]]; then
  echo "error: $SKILL not found — are you running this from a valid clone?" >&2
  exit 1
fi

# Detect shell. We only know how to safely edit ~/.bashrc; other shells get
# a manual-setup pointer instead of a mangled rc file.
shell_name="$(basename "${SHELL:-}")"
if [[ "$shell_name" != "bash" ]]; then
  cat >&2 <<EOF
error: this installer only edits ~/.bashrc (your \$SHELL is "$shell_name").

For other shells, do the equivalent manually:
  1. Run: bash $0 --files-only
     (writes ~/.copilot-instructions/superpowers-bootstrap.md without
      touching any rc file)
  2. Add this line to your shell's rc file:
       export COPILOT_CUSTOM_INSTRUCTIONS_DIRS="\$HOME/.copilot-instructions\${COPILOT_CUSTOM_INSTRUCTIONS_DIRS:+,\$COPILOT_CUSTOM_INSTRUCTIONS_DIRS}"
  3. Restart your shell.
EOF
  exit 1
fi

files_only=false
if [[ "${1:-}" == "--files-only" ]]; then
  files_only=true
fi

# --- Write the bootstrap file -----------------------------------------------

mkdir -p "$INSTR_DIR"

python3 - "$SKILL" "$BOOTSTRAP" <<'PY'
import re, sys
skill_path, out_path = sys.argv[1], sys.argv[2]
text = open(skill_path, encoding="utf-8").read()
m = re.match(r"^---\n.*?\n---\n", text, re.DOTALL)
body = text[m.end():] if m else text
with open(out_path, "w", encoding="utf-8") as f:
    f.write(body)
print(f"Wrote {out_path} ({len(body)} bytes)")
PY

if $files_only; then
  echo
  echo "Files-only mode complete. Add the export line to your shell rc file"
  echo "manually (see usage above) to enable the global bootstrap."
  exit 0
fi

# --- Edit ~/.bashrc ---------------------------------------------------------

# If the user has a manual export OUTSIDE our sentinel block, warn and stop.
if grep -nE '^[[:space:]]*export[[:space:]]+COPILOT_CUSTOM_INSTRUCTIONS_DIRS' "$BASHRC" 2>/dev/null \
   | grep -v "$SENTINEL_START\|$SENTINEL_END" >/dev/null 2>&1; then
  # Only warn if those matches aren't inside our managed block.
  in_block=$(awk -v s="$SENTINEL_START" -v e="$SENTINEL_END" '
    $0 ~ s {in=1; next}
    $0 ~ e {in=0; next}
    /^[[:space:]]*export[[:space:]]+COPILOT_CUSTOM_INSTRUCTIONS_DIRS/ && !in {print NR}
  ' "$BASHRC" 2>/dev/null || true)
  if [[ -n "$in_block" ]]; then
    cat >&2 <<EOF
warning: an existing 'export COPILOT_CUSTOM_INSTRUCTIONS_DIRS=' line was
found in $BASHRC at line(s): $in_block
(outside this installer's managed sentinel block).

Skipping the .bashrc edit to avoid clobbering your config.

Resolution: either (a) delete your manual line and re-run this installer,
or (b) ensure your manual line includes "\$HOME/.copilot-instructions" in
its comma-separated list.

The bootstrap file at $BOOTSTRAP was still written/refreshed.
EOF
    exit 0
  fi
fi

# Build the managed block.
read -r -d '' BLOCK <<EOF || true
$SENTINEL_START
export COPILOT_CUSTOM_INSTRUCTIONS_DIRS="\$HOME/.copilot-instructions\${COPILOT_CUSTOM_INSTRUCTIONS_DIRS:+,\$COPILOT_CUSTOM_INSTRUCTIONS_DIRS}"
$SENTINEL_END
EOF

if grep -Fq "$SENTINEL_START" "$BASHRC" 2>/dev/null; then
  # Replace existing managed block in place using a temp file (sed -i avoided
  # because the block contains $ that needs literal handling).
  tmp="$(mktemp)"
  awk -v s="$SENTINEL_START" -v e="$SENTINEL_END" -v blk="$BLOCK" '
    BEGIN {skip=0; replaced=0}
    $0 == s {skip=1; if (!replaced) {print blk; replaced=1}; next}
    $0 == e {skip=0; next}
    !skip {print}
  ' "$BASHRC" > "$tmp"
  mv "$tmp" "$BASHRC"
  echo "Updated managed block in $BASHRC"
else
  {
    printf '\n%s\n' "$BLOCK"
  } >> "$BASHRC"
  echo "Appended managed block to $BASHRC"
fi

# --- Done -------------------------------------------------------------------

cat <<EOF

Global bootstrap installed.

Next step: either run 'source ~/.bashrc' in your existing shells, or just
start a new shell. After that, any 'copilot' session in any directory will
load the using-superpowers discipline automatically — no per-repo AGENTS.md
needed.

Verify with:
  source ~/.bashrc
  echo "\$COPILOT_CUSTOM_INSTRUCTIONS_DIRS"   # should start with \$HOME/.copilot-instructions
  cd /tmp && copilot -p "what skills do you have?" --allow-all-tools

EOF
