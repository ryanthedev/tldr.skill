#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STYLE_SRC="$SCRIPT_DIR/output-styles/tldr.md"
RULE_SRC="$SCRIPT_DIR/RULE.md"

DO_CLAUDE=0
DO_GEMINI=0
DO_CODEX=0
EXPLICIT=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [--claude] [--gemini] [--codex] [--all]

Installs tldr into your coding agents:
  --claude   Install Claude Code output style (~/.claude/output-styles/tldr.md)
             and set "outputStyle": "tldr" in ~/.claude/settings.json
  --gemini   Add/update ## Communication (tldr) in ~/.gemini/GEMINI.md
  --codex    Add/update ## Communication (tldr) in ~/.codex/AGENTS.md
  --all      Install for all three agents

With no flags, installs for every agent directory (~/.claude, ~/.gemini, ~/.codex)
that already exists on this machine.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --claude) DO_CLAUDE=1; EXPLICIT=1 ;;
    --gemini) DO_GEMINI=1; EXPLICIT=1 ;;
    --codex)  DO_CODEX=1;  EXPLICIT=1 ;;
    --all)    DO_CLAUDE=1; DO_GEMINI=1; DO_CODEX=1; EXPLICIT=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown flag: $arg" >&2; usage >&2; exit 1 ;;
  esac
done

if [ "$EXPLICIT" -eq 0 ]; then
  [ -d "$HOME/.claude" ] && DO_CLAUDE=1
  [ -d "$HOME/.gemini" ] && DO_GEMINI=1
  [ -d "$HOME/.codex" ]  && DO_CODEX=1
fi

if [ "$DO_CLAUDE" -eq 0 ] && [ "$DO_GEMINI" -eq 0 ] && [ "$DO_CODEX" -eq 0 ]; then
  echo "No agent directories found (~/.claude, ~/.gemini, ~/.codex)." >&2
  echo "Pass --claude, --gemini, --codex, or --all to create them." >&2
  exit 1
fi

upsert_rule_block() {
  local target="$1"
  mkdir -p "$(dirname "$target")"
  python3 - "$target" "$RULE_SRC" <<'PY'
import pathlib, re, sys

target = pathlib.Path(sys.argv[1])
rule = pathlib.Path(sys.argv[2]).read_text().strip()

if not target.exists():
    target.write_text(rule + "\n")
    print(f"Created {target}")
    sys.exit(0)

text = target.read_text()
pattern = re.compile(r"(?ms)^## Communication \(tldr\)\n.*?(?=^## |\Z)")

if pattern.search(text):
    updated = pattern.sub(rule + "\n\n", text, count=1).rstrip() + "\n"
    if updated == text:
        print(f"Up to date: {target}")
    else:
        target.write_text(updated)
        print(f"Updated {target}")
else:
    sep = "\n\n" if text.strip() else ""
    target.write_text(text.rstrip() + sep + rule + "\n")
    print(f"Appended to {target}")
PY
}

if [ "$DO_CLAUDE" -eq 1 ]; then
  mkdir -p "$HOME/.claude/output-styles"
  cp "$STYLE_SRC" "$HOME/.claude/output-styles/tldr.md"
  echo "Installed $HOME/.claude/output-styles/tldr.md"

  python3 - "$HOME/.claude/settings.json" <<'PY'
import json, pathlib, sys

p = pathlib.Path(sys.argv[1])
data = json.loads(p.read_text()) if p.exists() else {}
old = data.get("outputStyle")
data["outputStyle"] = "tldr"
p.write_text(json.dumps(data, indent=2) + "\n")
if old == "tldr":
    print(f"Up to date: {p} (outputStyle=tldr)")
else:
    print(f"Updated {p} (outputStyle: {old!r} -> 'tldr')")
PY
fi

if [ "$DO_GEMINI" -eq 1 ]; then
  upsert_rule_block "$HOME/.gemini/GEMINI.md"
fi

if [ "$DO_CODEX" -eq 1 ]; then
  upsert_rule_block "$HOME/.codex/AGENTS.md"
fi
