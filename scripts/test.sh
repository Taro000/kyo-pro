#!/usr/bin/env bash
# コンパイルしてサンプルケースを一括テストする
# 使い方: test.sh [タスクディレクトリ] [--debug]
#   引数なし: カレントディレクトリの main.cpp を対象
#   --debug : -g3 -O0 -D_GLIBCXX_DEBUG でビルド（範囲外アクセス等を検出）
set -eu
export PATH="$HOME/.local/bin:$PATH"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIR="."
MODE="release"
for arg in "$@"; do
    case "$arg" in
        --debug) MODE="debug" ;;
        *) DIR="$arg" ;;
    esac
done
cd "$DIR"

if [ ! -f main.cpp ]; then
    echo "エラー: $(pwd) に main.cpp がありません" >&2
    exit 1
fi

CXX=g++-16
FLAGS=(-std=gnu++23 -Wall -Wextra -DLOCAL "-I$ROOT/lib/ac-library")
if [ "$MODE" = "debug" ]; then
    FLAGS+=(-g3 -O0 -D_GLIBCXX_DEBUG)
else
    FLAGS+=(-O2)
fi

echo "[build] $CXX ${FLAGS[*]} -o a.out main.cpp"
"$CXX" "${FLAGS[@]}" -o a.out main.cpp

if [ -d tests ]; then
    exec oj test -c ./a.out -d tests
else
    echo "[info] tests/ ディレクトリがないためサンプルテストはスキップ。./a.out で手動実行できます。"
fi
