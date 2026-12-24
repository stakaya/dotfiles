# 開発ツール用エイリアス設定

# Android開発用エイリアス
# 参考: https://developer.android.com/studio/command-line/jarsigner
alias adbinstall='find ./ -name *.apk | fzf | xargs adb install -r'
alias adblogcat='pidcat `adb shell pm list package | sed -e s/package:// | fzf`'
alias adbreset='adb kill-server; adb start-server'
alias adbscreencap='FILE=`date +"%Y%m%d%I%m%S"`.png && adb shell screencap -p /sdcard/$FILE && adb pull /sdcard/$FILE $HOME/Desktop/$FILE && adb shell rm /sdcard/$FILE && open $HOME/Desktop/$FILE'
alias adbuninstall='adb shell pm list package | sed -e s/package:// | fzf | xargs adb uninstall'
alias apkpull='adb shell pm list package -f | sed -e "s/package:\([^=]*\).*/\1/g" | fzf | xargs adb pull'
alias apkcheck='jarsigner -verify -verbose -certs $1'
alias adbdebug='cd $ANDROID_HOME/emulator && ./emulator -avd $1'

# iOS開発用エイリアス
alias ioslist='xcrun simctl list devices'
alias iosclean='xcrun simctl delete unavailable'
alias iosreset='killall Simulator 2>/dev/null; \
killall -9 com.apple.CoreSimulator.CoreSimulatorService 2>/dev/null; \
xcrun simctl delete unavailable'

# Python仮想環境の作成と有効化
alias venv="python -m venv venv && source venv/bin/activate"
alias gvenv="python -m venv ~/.venvs/global && source ~/.venvs/bin/activate"
alias python="python3"
alias pip="pip3"

# Homebrewの一括メンテナンス
# クリーンアップ、更新、アップグレードを順次実行
# 参考: https://brew.sh/
alias brewclean='brew cleanup && brew update && brew upgrade && brew upgrade --cask'

# 実行中Dockerコンテナへの対話的接続
# fzfで選択したコンテナにシェルで接続
# 参考: https://docs.docker.com/
alias indocker='docker exec -it `docker ps -a -f status=running --format "{{.Names}}" | fzf` sh'

# tmux起動設定
# UTF-8サポート（-u）と256色対応（-2）を有効化
alias tmux='tmux -u -2'

# copilot
alias copilot='copilot --no-ask-user'

# AWS MFA
# security add-generic-password -a "$USER" -s "aws-mfa-secret" -w "あなたのMFAシークレットキー"
# security add-generic-password -a "$USER" -s "aws-mfa-arn" -w "arn:aws:iam::123456789012:mfa/あなたのデバイス名"
alias awsmfa='awsmfa \
--serial-number "$(security find-generic-password -a "$USER" -s "aws-mfa-arn" -w)" \
"$(oathtool --totp --base32 "$(security find-generic-password -a "$USER" -s "aws-mfa-secret" -w)")"'

# codex
alias codexl='OMLX_API_KEY="$(/usr/bin/python3 -c "import json,pathlib; print(json.loads(pathlib.Path.home().joinpath(\".omlx/settings.json\").read_text())[\"auth\"][\"api_key\"])")" codex --model Qwen4-35B-A3B-oQ3e-mtp -c model_provider=\"omlx\" -c model_catalog_json=\"$HOME/.codex/catalogs/models-qwen3-ollama.json\"'

# oMLX のヘルスチェック待ち後にローカル pi エージェントを起動
alias pil="echo 'Waiting for oMLX (127.0.0.1:8000)...'; until curl --noproxy '*' -fsS http://127.0.0.1:8000/health >/dev/null 2>&1; do sleep 1; done; echo 'oMLX is ready!'; env NO_PROXY=127.0.0.1,localhost no_proxy=127.0.0.1,localhost PI_OFFLINE=1 pi --offline --no-mcp --model omlx/Qwen4-35B-A3B-oQ3e-mtp --models omlx/Qwen4-35B-A3B-oQ3e-mtp --thinking off"
