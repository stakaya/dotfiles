# エージェント共通ルールの配布

このディレクトリには、複数のコーディングエージェントで使う共通ルールと、それをホームディレクトリおよびプロジェクトへ配布するスクリプトがある。

## ファイル

| ファイル | 用途 |
| --- | --- |
| `AGENTS.md` | エージェント共通の作業・コミュニケーション・検証ルール |
| `SUBAGENTS.md` | 親が委譲時だけ読む CLI 手順 |
| `PROJECT.stub.md` | プロジェクト固有のルールを書き足すためのひな形 |
| `distribute-agents-md.sh` | 共通ルールをホーム側へコピーし、プロジェクト側に追記用ファイルを配置するスクリプト |

## 使い方

リポジトリのルートから、共通ルールのファイルと適用先プロジェクトを指定して実行します。

```bash
bash ./agents/distribute-agents-md.sh ./agents/AGENTS.md /path/to/project
```

第1引数は配布元の共通 `AGENTS.md`、第2引数はプロジェクトのディレクトリです。第2引数を省略すると、カレントディレクトリがプロジェクトとして使われます。

```bash
# プロジェクトの AGENTS.md を配布元として、カレントディレクトリに適用
bash ./agents/distribute-agents-md.sh

# 配布元を省略して、指定プロジェクトに適用
bash ./agents/distribute-agents-md.sh "" /path/to/project
```

配布元を省略した場合は、カレントディレクトリの `AGENTS.md` を優先し、なければこのスクリプトと同じディレクトリの `AGENTS.md` を使います。実行方法を確認するには次を実行してください。

```bash
bash ./agents/distribute-agents-md.sh --help
```

## 配置先と上書き動作

スクリプトと同じ場所の `SUBAGENTS.md` を毎回 `~/.config/agents/SUBAGENTS.md` に上書きします。委譲を許可する AI サービスはプロジェクトのルールに明記してください。許可が不明なら親が処理します。

スクリプトは共通ルールを次のホーム側ファイルへコピーします。これらは実行のたびに上書きされます。

- Claude Code: `~/.claude/rules/AGENTS.md`
- Codex: `~/.codex/AGENTS.md`
- Grok Build: `~/.grok/AGENTS.md`
- Cursor: `~/.cursor/rules/AGENTS.mdc`（`alwaysApply: true` の User Rule）
- Antigravity: `~/.gemini/AGENTS.md`
- pi agent: `~/.pi/agent/AGENTS.md`
- OpenCode: `~/.config/opencode/AGENTS.md`
- Copilot: `~/.copilot/copilot-instructions.md`

プロジェクト側には次のファイルを配置します。既存ファイルがある場合は上書きせず、そのまま残します。

- `AGENTS.md`（Claude Code、Codex、Cursor、Antigravity、OpenCode 向け）
- `.github/copilot-instructions.md`（Copilot 向け）

新規作成するファイルには `PROJECT.stub.md` の内容が使われます。プロジェクト固有の設定は各ファイルに追記してください。

## 注意点

- ホーム側の共通ファイルは上書きされるため、実行前に配布元と適用先を確認してください。
- 配布元ファイルが見つからない場合、または指定したファイルが存在しない場合はエラーで終了します。
- Claude Code は既存の `CLAUDE.md`、`CLAUDE.local.md`、`.claude/CLAUDE.md` があると、標準設定ではプロジェクトの `AGENTS.md` を読みません。両方を読み込むには Project instructions を `claude-md-and-agents-md` に設定してください。
- Cursor の User Rules は `~/.cursor/rules` の `.mdc` だけを読みます。スクリプトと同じ場所の `SUBAGENTS.md` を毎回 `~/.config/agents/SUBAGENTS.md` に上書きします。委譲を許可する AI サービスはプロジェクトのルールに明記してください。許可が不明なら親が処理します。

スクリプトは共通ルールを `alwaysApply: true` の frontmatter 付きで書きます。設定画面のアカウント同期テキストには書きません。
