#!/usr/bin/env bash
# Claude Starter Kit: installs the useful parts of Anthropic's public repos into Claude Code.
#   ./install.sh                 # core + dev (recommended)
#   ./install.sh --all           # core + dev + builder + learning lab
#   ./install.sh core builder    # pick packs: core | dev | builder | lab
#   ./install.sh --dry-run ...   # print what would happen, change nothing
set -euo pipefail

DRY=0; PACKS=()
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    --all) PACKS=(core dev builder lab) ;;
    core|dev|builder|lab) PACKS+=("$a") ;;
    -h|--help) sed -n 2,7p "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 1 ;;
  esac
done
[ ${#PACKS[@]} -eq 0 ] && PACKS=(core dev)
has() { local p; for p in "${PACKS[@]}"; do [ "$p" = "$1" ] && return 0; done; return 1; }

KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
LAB_DIR="${CLAUDE_LAB_DIR:-$HOME/claude-lab}"
ok=0; failed=()

run() { echo "  \$ $*"; [ $DRY -eq 1 ] && return 0; "$@"; }
plugin() {
  if run claude plugin install "$1" >/dev/null 2>&1 || [ $DRY -eq 1 ]; then
    echo "  ✓ $1"; ok=$((ok+1))
  else
    echo "  ✗ $1"; failed+=("$1")
  fi
}

echo "Claude Starter Kit: packs = ${PACKS[*]}"
command -v git >/dev/null || { echo "git is required" >&2; exit 1; }
if ! command -v claude >/dev/null; then
  echo "Claude Code is not installed. Install it first:"
  echo "  curl -fsSL https://claude.ai/install.sh | bash"
  exit 1
fi

echo; echo "▸ Marketplaces"
run claude plugin marketplace add anthropics/skills      >/dev/null 2>&1 || true   # anthropic-agent-skills
run claude plugin marketplace add anthropics/claude-code >/dev/null 2>&1 || true   # claude-code-plugins
run claude plugin marketplace update >/dev/null 2>&1 || true

if has core; then
  echo; echo "▸ core: the document skills behind Claude's Word/PDF/PowerPoint/Excel output + skill authoring"
  plugin document-skills@anthropic-agent-skills     # docx, pdf, pptx, xlsx
  plugin example-skills@anthropic-agent-skills      # skill-creator, frontend-design, mcp-builder, webapp-testing, ...
fi

if has dev; then
  echo; echo "▸ dev: Anthropic's own Claude Code workflow plugins"
  for p in code-review commit-commands feature-dev pr-review-toolkit security-guidance hookify; do
    plugin "$p@claude-code-plugins"
  done
fi

if has builder; then
  echo; echo "▸ builder: for building on the Claude API / Agent SDK"
  plugin claude-api@anthropic-agent-skills
  plugin agent-sdk-dev@claude-code-plugins
  plugin plugin-dev@claude-code-plugins
fi

if has lab; then
  echo; echo "▸ lab: cloning the learning repos to $LAB_DIR"
  run mkdir -p "$LAB_DIR"
  for r in anthropic-cookbook claude-quickstarts courses; do
    if [ -d "$LAB_DIR/$r/.git" ]; then run git -C "$LAB_DIR/$r" pull -q --ff-only || true
    else run git clone -q --depth 1 "https://github.com/anthropics/$r.git" "$LAB_DIR/$r"; fi
  done
  [ -f "$LAB_DIR/CLAUDE.md" ] || run cp "$KIT_DIR/templates/lab-CLAUDE.md" "$LAB_DIR/CLAUDE.md"
  echo "  ✓ open it with:  cd $LAB_DIR && claude"
fi

echo; echo "▸ Global instructions"
if [ -f "$HOME/.claude/CLAUDE.md" ]; then
  echo "  ~/.claude/CLAUDE.md already exists, left untouched (see templates/CLAUDE.md to merge by hand)"
else
  run mkdir -p "$HOME/.claude"; run cp "$KIT_DIR/templates/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
  echo "  ✓ installed ~/.claude/CLAUDE.md"
fi

echo; echo "Done: $ok plugins installed${failed[*]:+, failed: ${failed[*]}}."
echo "Restart Claude Code, then run /plugin to see them. Try: \"use the pdf skill to ...\" or /code-review"
[ ${#failed[@]} -eq 0 ]
