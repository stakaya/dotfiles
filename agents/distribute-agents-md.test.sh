#!/usr/bin/env bash
# ホームを一時ディレクトリに向け、Copilot と Cursor の共通配布先を確認する。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="${SCRIPT_DIR}/distribute-agents-md.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

export HOME="${TMP}/home"
mkdir -p "$HOME"
PROJECT="${TMP}/project"
mkdir -p "$PROJECT"
SOURCE="${TMP}/AGENTS.md"
printf 'common-rule\n' > "$SOURCE"

help_text="$(bash "$SCRIPT" --help)"
grep -q '~/.copilot/copilot-instructions.md' <<<"$help_text"
grep -q '~/.cursor/rules/AGENTS.mdc' <<<"$help_text"

guide="$HOME/.config/agents/SUBAGENTS.md"
grep -Fq '~/.config/agents/SUBAGENTS.md' <<<"$help_text"
grep -Fq '~/.config/agents/SUBAGENTS.md' "$SCRIPT_DIR/AGENTS.md"

expect_cursor() {
  {
    printf '%s\n' '---' 'alwaysApply: true' '---' ''
    cat "$SOURCE"
  } > "${TMP}/expected-cursor.mdc"
  cmp -s "${TMP}/expected-cursor.mdc" "${HOME}/.cursor/rules/AGENTS.mdc"
}

bash "$SCRIPT" "$SOURCE" "$PROJECT" >/dev/null
cmp "$SCRIPT_DIR/SUBAGENTS.md" "$guide"

dest="${HOME}/.copilot/copilot-instructions.md"
[[ -f "$dest" ]]
cmp -s "$SOURCE" "$dest"
expect_cursor
[[ -f "$PROJECT/.github/copilot-instructions.md" ]]
[[ -f "$PROJECT/AGENTS.md" ]]

# 再実行しても、既存のプロジェクトファイルは上書きしない
printf 'project-specific\n' > "$PROJECT/.github/copilot-instructions.md"
printf 'old-guide\n' > "$guide"
printf 'project-rules\n' > "$PROJECT/AGENTS.md"
printf 'updated-common\n' > "$SOURCE"
bash "$SCRIPT" "$SOURCE" "$PROJECT" >/dev/null
cmp "$SCRIPT_DIR/SUBAGENTS.md" "$guide"
cmp -s "$SOURCE" "$dest"
expect_cursor
grep -qx 'project-specific' "$PROJECT/.github/copilot-instructions.md"

grep -qx 'project-rules' "$PROJECT/AGENTS.md"
echo "ok"
