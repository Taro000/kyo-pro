#!/usr/bin/env bash
# AtCoderのセッションを oj / acc に設定する（初回とセッション切れ時に実行）
# AtCoderはCloudflare Turnstile導入によりCLIからの自動ログインが不可のため、
# ブラウザのセッションクッキーを取り込む方式を使う。セッションは約半年有効。
set -eu
export PATH="$HOME/.local/bin:$PATH"

cat <<'EOS'
=== AtCoder ログイン設定 ===
1. ブラウザで https://atcoder.jp にログインする
2. DevTools を開く (Cmd+Option+I) → Application → Cookies → https://atcoder.jp
3. REVEL_SESSION の Value をコピーする
4. 下のプロンプトに貼り付ける（oj と acc の両方に保存されます）
EOS

aclogin

echo ""
echo "--- 動作確認 (oj) ---"
if oj login --check https://atcoder.jp; then
    echo "ログイン設定が完了しました。"
else
    echo "確認に失敗しました。REVEL_SESSION の値を確認して再実行してください。" >&2
    exit 1
fi
