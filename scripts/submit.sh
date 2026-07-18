#!/usr/bin/env bash
# AtCoder への提出補助
# 使い方: submit.sh [タスクディレクトリ]
#   引数なし: カレントディレクトリを対象
#
# AtCoder は提出フォームにも Cloudflare Turnstile を導入したため、
# acc/oj による CLI からの直接提出は不可能（"× Error." で弾かれる）。
# 代わりに main.cpp をクリップボードにコピーし、問題選択済みの提出ページを
# ブラウザで開く。エディタ欄に Cmd+V で貼り付けて Submit すればよい。
set -eu

DIR="${1:-.}"
cd "$DIR"

if [ ! -f main.cpp ]; then
    echo "エラー: main.cpp が見つかりません ($PWD)" >&2
    exit 1
fi
if [ ! -f ../contest.acc.json ]; then
    echo "エラー: ../contest.acc.json が見つかりません（acc で作ったタスクディレクトリで実行すること）" >&2
    exit 1
fi

TASK_DIRNAME="$(basename "$PWD")"
URL="$(python3 - ../contest.acc.json "$TASK_DIRNAME" <<'EOF'
import json, sys
data = json.load(open(sys.argv[1]))
dirname = sys.argv[2]
for task in data["tasks"]:
    if task.get("directory", {}).get("path") == dirname:
        print(f'https://atcoder.jp/contests/{data["contest"]["id"]}/submit?taskScreenName={task["id"]}')
        break
else:
    sys.exit(f'エラー: contest.acc.json にディレクトリ "{dirname}" のタスクがありません')
EOF
)"

pbcopy < main.cpp
echo "main.cpp をクリップボードにコピーしました。"
echo "提出ページを開きます: $URL"
echo "→ ソースコード欄に Cmd+V で貼り付けて提出（言語: C++ 23 (gcc)）"
open "$URL"
