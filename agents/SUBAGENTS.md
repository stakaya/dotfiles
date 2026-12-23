# 子エージェントの実行（親専用）

指定 CLI があればそれだけを使い、使えなければ理由を返す。指定がなければ許可済みの候補を上から試し、全候補が使えなければ親が処理する。

読み取りは読取専用、編集は作業先の担当ファイルに限定する。下表の引数だけで権限を保証できるとは限らない。事前に制限を確認し、サンドボックス解除・一括承認（`--auto` 等）・認証情報の出力は禁止。

| CLI | 事前確認 | 実行例（作業先で実行） |
| --- | --- | --- |
| agy | `agy models` | `agy --model gemini-helium-medium --print-timeout 10m --output-format json` |
| copilot | `timeout 15 copilot --model auto --silent --no-ask-user --no-auto-update -p "ping"` | `copilot --model auto --silent --no-ask-user --no-auto-update` |
| pi | `pi auth check --provider omlx --model omlx/Qwen4-35B-A3B-oQ3e-mtp --json` | `pi --provider omlx --model omlx/Qwen4-35B-A3B-oQ3e-mtp --thinking off --print --mode json --tools read,grep,find,ls` |
| grok | `grok models` | `grok -p --output-format json` |
| opencode | `opencode auth list` | `opencode run --standalone --model opencode/big-pickle` |
| codex | `codex login status` | `codex exec -m gpt-6-luna --sandbox read-only --json -` |
| claude | `claude auth status` | `claude -p --model haiku --permission-mode dontAsk --output-format json` |

## 実行例（Bash）

`WORKDIR` は絶対パス。引数は表から1件選ぶ。短い確認は120秒、通常600秒、ローカル初回・混雑時は900秒。

```bash
run_child() (
  cd "${WORKDIR:?}" || exit 1
  tmp=$(mktemp -d) || exit 1
  trap 'rm -f "$tmp/prompt" "$tmp/out" "$tmp/err"; rmdir "$tmp"' EXIT
  cat > "$tmp/prompt" <<'PROMPT' || exit 1
あなたは子。再委譲・通知・todo.md 更新は禁止。
ここに作業先、依頼、担当ファイル、権限、禁止事項、完了条件を書く。
PROMPT
  rc=0
  timeout "${SECONDS_LIMIT:-600}" "$@" < "$tmp/prompt" > "$tmp/out" 2> "$tmp/err" || rc=$?
  cat "$tmp/out"
  cat "$tmp/err" >&2
  exit "$rc"
)
```

## 判定

- 終了コード・stderr・本文・`git status`・差分を確認。非0、空回答、権限拒否、エラー、依頼未達は失敗。
- agy は `status=SUCCESS` と `response`、Claude は `is_error=false` と `result`、Codex は `turn.completed` と `turn.failed` なしを確認。pi の `error`・`aborted` は失敗。
- 未導入・認証失敗・モデル利用不可・処理開始前の起動失敗のみ理由を記録して次へ。開始後は重複実行せず原因を報告する。
- タイムアウト時は残存プロセスと途中変更を確認し、同じ CLI での継続可否を判断する。メモリ不足時は原因を記録し、別のローカル CLI で即再試行しない。
