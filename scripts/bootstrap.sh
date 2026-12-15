#!/usr/bin/env bash
#
# Clone (or fast-forward update) tobywise/agent-skills into a local checkout
# and run scripts/install.sh, forwarding any flags (such as --with-policy).
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/tobywise/agent-skills/main/scripts/bootstrap.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/tobywise/agent-skills/main/scripts/bootstrap.sh | bash -s -- --with-policy
#
# Environment overrides:
#   AGENT_SKILLS_DIR   target checkout directory (default: ~/.local/share/agent-skills)
#   AGENT_SKILLS_REPO  git remote URL (default: https://github.com/tobywise/agent-skills.git)

set -Eeuo pipefail

REPO_URL="${AGENT_SKILLS_REPO:-https://github.com/tobywise/agent-skills.git}"
INSTALL_DIR="${AGENT_SKILLS_DIR:-$HOME/.local/share/agent-skills}"

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null 2>&1 || die "git is required"

if [ -d "$INSTALL_DIR/.git" ]; then
  if [ -n "$(git -C "$INSTALL_DIR" status --porcelain)" ]; then
    die "$INSTALL_DIR has uncommitted changes; commit or stash them before updating"
  fi
  printf 'Updating %s...\n' "$INSTALL_DIR"
  git -C "$INSTALL_DIR" pull --ff-only
elif [ -e "$INSTALL_DIR" ] && [ -n "$(ls -A "$INSTALL_DIR" 2>/dev/null || true)" ]; then
  die "$INSTALL_DIR exists and is not a git checkout; set AGENT_SKILLS_DIR to another path"
else
  printf 'Cloning %s into %s...\n' "$REPO_URL" "$INSTALL_DIR"
  mkdir -p "$(dirname "$INSTALL_DIR")"
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

exec bash "$INSTALL_DIR/scripts/install.sh" "$@"
