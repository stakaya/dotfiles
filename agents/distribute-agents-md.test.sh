#!/usr/bin/env bash
# ホームを一時ディレクトリに向け、Copilot の共通配布先を確認する。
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

bash "$SCRIPT" "$SOURCE" "$PROJECT" >/dev/null

dest="${HOME}/.copilot/copilot-instructions.md"
[[ -f "$dest" ]]
cmp -s "$SOURCE" "$dest"
[[ -f "$PROJECT/.github/copilot-instructions.md" ]]
[[ -f "$PROJECT/AGENTS.md" ]]

# 再実行しても、既存のプロジェクトファイルは上書きしない
printf 'project-specific\n' > "$PROJECT/.github/copilot-instructions.md"
printf 'updated-common\n' > "$SOURCE"
bash "$SCRIPT" "$SOURCE" "$PROJECT" >/dev/null
cmp -s "$SOURCE" "$dest"
grep -qx 'project-specific' "$PROJECT/.github/copilot-instructions.md"

echo "ok"
