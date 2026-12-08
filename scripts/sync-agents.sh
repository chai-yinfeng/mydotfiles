#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"

MODE="sync"
BACKUP_CONFLICTS="false"
SKIP_PLAYWRIGHT="false"

usage() {
  cat <<'EOF'
Usage: scripts/sync-agents.sh [OPTIONS]

Idempotently link global AGENTS.md, CLAUDE.md, subagents, and repo-maintained
skills into the shared ~/.agents/skills hub and supported agent harnesses.

Options:
  --check             Dry-run check only; do not create directories or symlinks
  --backup            Move conflicting targets to <path>.bak.<timestamp> before linking
  --skip-playwright   Do not link skills/playwright (useful on headless servers)
  -h, --help          Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --check)
      MODE="check"
      shift
      ;;
    --backup)
      BACKUP_CONFLICTS="true"
      shift
      ;;
    --skip-playwright)
      SKIP_PLAYWRIGHT="true"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
OMP_AGENT_DIR="${OMP_AGENT_DIR:-$HOME/.omp/agent}"
OPENCODE_CONFIG_DIR="${OPENCODE_CONFIG_DIR:-$HOME/.config/opencode}"
PI_AGENT_DIR="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"
GEMINI_CONFIG_DIR="${GEMINI_CONFIG_DIR:-$HOME/.gemini/config}"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
AGENTS_SKILLS_DIR="${AGENTS_SKILLS_DIR:-$HOME/.agents/skills}"

CONFLICTS=0
BROKEN_LINKS=0

link_entry() {
  local src="$1"
  local dest="$2"
  local label="$3"

  if [[ ! -e "$src" ]]; then
    printf '[error] missing source for %s: %s\n' "$label" "$src" >&2
    CONFLICTS=$((CONFLICTS + 1))
    return
  fi

  if [[ -L "$dest" ]]; then
    local current
    current="$(readlink "$dest")"
    if [[ "$current" == "$src" ]]; then
      printf '[ok] %s -> %s\n' "$dest" "$src"
      return
    fi
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ "$MODE" == "check" ]]; then
      printf '[conflict] %s exists and does not point to %s\n' "$dest" "$src"
      CONFLICTS=$((CONFLICTS + 1))
      return
    fi
    if [[ "$BACKUP_CONFLICTS" == "true" ]]; then
      local backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
      mv "$dest" "$backup"
      printf '[backup] moved %s -> %s\n' "$dest" "$backup"
    else
      printf '[conflict] %s already exists (re-run with --backup to replace): expected -> %s\n' "$dest" "$src" >&2
      CONFLICTS=$((CONFLICTS + 1))
      return
    fi
  else
    if [[ "$MODE" == "check" ]]; then
      printf '[missing] %s -> %s\n' "$dest" "$src"
      return
    fi
  fi

  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  printf '[linked] %s -> %s\n' "$dest" "$src"
}

ensure_dir() {
  local dir="$1"
  if [[ -d "$dir" ]]; then
    return
  fi
  if [[ "$MODE" == "check" ]]; then
    printf '[missing] directory %s\n' "$dir"
    return
  fi
  mkdir -p "$dir"
  printf '[mkdir] %s\n' "$dir"
}

printf '== Rules & Subagents ==\n'
link_entry "$REPO_ROOT/codex/AGENTS.md" "$CODEX_HOME_DIR/AGENTS.md" "Codex AGENTS.md"
link_entry "$REPO_ROOT/codex/AGENTS.md" "$OMP_AGENT_DIR/AGENTS.md" "omp AGENTS.md"
link_entry "$REPO_ROOT/codex/AGENTS.md" "$OPENCODE_CONFIG_DIR/AGENTS.md" "OpenCode AGENTS.md"
link_entry "$REPO_ROOT/codex/AGENTS.md" "$PI_AGENT_DIR/AGENTS.md" "Pi AGENTS.md"
link_entry "$REPO_ROOT/codex/AGENTS.md" "$GEMINI_CONFIG_DIR/AGENTS.md" "Antigravity AGENTS.md"
link_entry "$REPO_ROOT/claude/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md" "Claude CLAUDE.md"
link_entry "$REPO_ROOT/claude/agents/implementer.md" "$CLAUDE_DIR/agents/implementer.md" "Claude implementer agent"

printf '\n== Shared Skills Hub ==\n'
ensure_dir "$AGENTS_SKILLS_DIR"
link_entry "$AGENTS_SKILLS_DIR" "$CLAUDE_DIR/skills" "Claude shared skills"

if [[ -d "$REPO_ROOT/skills" ]]; then
  for skill_dir in "$REPO_ROOT"/skills/*; do
    [[ -d "$skill_dir" ]] || continue
    skill_name="$(basename "$skill_dir")"
    if [[ "$skill_name" == "playwright" && "$SKIP_PLAYWRIGHT" == "true" ]]; then
      printf '[skip] playwright (--skip-playwright)\n'
      continue
    fi
    if [[ ! -f "$skill_dir/SKILL.md" ]]; then
      printf '[warn] skipping %s (no SKILL.md)\n' "$skill_dir"
      continue
    fi
    link_entry "$skill_dir" "$AGENTS_SKILLS_DIR/$skill_name" "skill $skill_name"
  done
fi

printf '\n== Doctor ==\n'
if [[ -d "$AGENTS_SKILLS_DIR" ]]; then
  for entry in "$AGENTS_SKILLS_DIR"/*; do
    [[ -e "$entry" || -L "$entry" ]] || continue
    name="$(basename "$entry")"
    if [[ -L "$entry" && ! -e "$entry" ]]; then
      printf '[broken] %s -> %s\n' "$entry" "$(readlink "$entry")" >&2
      BROKEN_LINKS=$((BROKEN_LINKS + 1))
      continue
    fi
    if [[ -d "$entry" && "$name" != "synced" && ! -f "$entry/SKILL.md" ]]; then
      printf '[info] non-skill directory in %s: %s\n' "$AGENTS_SKILLS_DIR" "$name"
    fi
  done
fi

expected_external_skills=(
  archify
  diagnosing-bugs
  frontend-design
  gh-fix-ci
  grill-me
  grilling
  impeccable
  pdf
  pptx
)

for skill_name in "${expected_external_skills[@]}"; do
  if [[ -f "$AGENTS_SKILLS_DIR/$skill_name/SKILL.md" ]]; then
    printf '[ok] external skill: %s\n' "$skill_name"
  else
    printf '[missing] external skill not installed: %s (see README.md)\n' "$skill_name"
  fi
done

for tool_info in \
  "node:archify and playwright skills" \
  "playwright-cli:sandboxed playwright skill (fallback: npx)" \
  "gh:gh-fix-ci skill" \
  "uv:Python skill helpers"
do
  tool="${tool_info%%:*}"
  purpose="${tool_info#*:}"
  if command -v "$tool" >/dev/null 2>&1; then
    printf '[ok] runtime tool: %s\n' "$tool"
  else
    printf '[warn] runtime tool not on PATH: %s (%s)\n' "$tool" "$purpose"
  fi
done

if [[ -L "$CLAUDE_DIR/skills" && -f "$OMP_AGENT_DIR/config.yml" ]]; then
  if ! grep -q "enableClaudeUser:[[:space:]]*false" "$OMP_AGENT_DIR/config.yml" 2>/dev/null; then
    printf '[note] %s links to %s; verify omp does not double-load Claude and Agents skills\n' "$CLAUDE_DIR/skills" "$AGENTS_SKILLS_DIR"
  fi
fi

if [[ "$CONFLICTS" -gt 0 || "$BROKEN_LINKS" -gt 0 ]]; then
  printf '\nCompleted with %d conflict(s) and %d broken link(s).\n' "$CONFLICTS" "$BROKEN_LINKS" >&2
  exit 1
fi

printf '\nDone.\n'
