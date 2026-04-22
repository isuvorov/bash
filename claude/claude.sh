
CLAUDE_BIN="${CLAUDE_BIN:-$(command -v claude 2>/dev/null || echo "$HOME/.local/bin/claude")}"

cl() {
  printf '\033]0;%s\007' "${PWD/#$HOME/~}"
  CLAUDE_CONFIG_DIR="$HOME/.claude" "$CLAUDE_BIN" "$@"
}
cl-yolo() {
  printf '\033]0;%s\007' "${PWD/#$HOME/~}"
  CLAUDE_CONFIG_DIR="$HOME/.claude" "$CLAUDE_BIN" --dangerously-skip-permissions "$@"
}

CLAUDE_SANDBOX="$(dirname "${BASH_SOURCE[0]:-${(%):-%x}}")/claude-sandbox.sh"


_cl-sandbox() {
  local config_dir="${1:?config_dir required}"
  shift
  CLAUDE_CONFIG_DIR="$config_dir" "$CLAUDE_SANDBOX" run --dangerously-skip-permissions "$@"
}

cl-yolo-sandbox() {
  _cl-sandbox "$HOME/.claude" "$@"
}

LOCAL_CLAUDE_SH="$(dirname "${BASH_SOURCE[0]:-${(%):-%x}}")/local-claude.sh"
if [ -f "$LOCAL_CLAUDE_SH" ]; then
  source "$LOCAL_CLAUDE_SH"
fi
