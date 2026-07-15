# kyo-pro — AtCoder 競技プログラミング環境

AtCoder用のC++環境。エディタはZed、コンパイラはHomebrew GCC 16（ジャッジは C++23 / GCC 15.2）。

## 日常のワークフロー

```bash
# 1. コンテスト開始（contests/ 配下に abc420/{a,b,...}/main.cpp とサンプルが生成される）
cd contests && acc new abc420

# 2. 実装（Zedで main.cpp を編集）

# 3. テスト（タスクディレクトリで実行、または Zed タスク「AtCoder: Test」）
../../scripts/test.sh          # scripts/test.sh contests/abc420/a でも可

# 4. 提出（タスクディレクトリで実行、または Zed タスク「AtCoder: Submit」）
acc submit -- -y
```

Zed では Cmd+Shift+P →「task: spawn」から `AtCoder: Test` / `Submit` / `New Contest` などを実行できる。

## Zed タスク
### 使い方

基本の起動方法: コマンドパレット（Cmd+Shift+P）で task: spawn と入力 → タスク一覧が出るので選択。実行するとZed下部のターミナルパネルに出力が表示されます。

デフォルトのキーバインドもあります:
- task: spawn（タスク一覧を開く）: Alt+Shift+T
- task: rerun（直前のタスクを再実行）: Alt+T ← 「編集→テスト→また編集→またテスト」のループではこれが一番便利です

重要な注意点: Test / Submit / Run は $ZED_DIRNAME（今アクティブなエディタタブのファイルがあるディレクトリ）を対象にします。つまり contests/abc420/a/main.cpp を開いた状態で AtCoder: Test を実行すればA問題がテストされる、という仕組みです。別のファイル（README等）を開いた状態で実行すると失敗します。

### 想定ワークフロー

1. AtCoder: New Contest → abc420 と入力（コンテスト開始時に1回）
2. contests/abc420/a/main.cpp を開いて実装
3. Alt+Shift+T → AtCoder: Test（2回目以降は Alt+T だけ）
4. 全部ACなら AtCoder: Submit

## コンパイル

```bash
g++-16 -std=gnu++23 -O2 -Wall -Wextra -DLOCAL -I<repo>/lib/ac-library -o a.out main.cpp
```

- AtCoder Library (ACL) は `lib/ac-library` にvendoring済み。`#include <atcoder/all>` で使える
- `scripts/test.sh --debug` で `-g3 -O0 -D_GLIBCXX_DEBUG`（範囲外アクセス検出）ビルド
- テンプレートの原本は `templates/cpp/main.cpp`（accの設定ディレクトリにsymlink済み）

## ログイン（初回・セッション切れ時）

AtCoderはCloudflare Turnstileにより CLI からの自動ログイン不可。ブラウザのクッキーを取り込む:

```bash
scripts/login.sh   # ブラウザで atcoder.jp にログイン → DevTools で REVEL_SESSION をコピーして貼り付け
```

セッションは約半年有効。`acc new` や `acc submit` が401/403で失敗し始めたら再実行する。

## 構成メモ

- Zed の clangd はスタンドアロン版 22.1.6（`~/.local/opt/clangd_22.1.6`、symlink `~/.local/bin/clangd`）。Apple 付属の clangd (clang 16) は GCC 16 のヘッダ（`__builtin_popcountg` や C++23 の `substr &&`）を解釈できないため使わない
- `.clangd` は `-nostdinc++` + GCC の libstdc++ パスを明示指定する方式。**query-driver は使わないこと**（clangd が SDK の stddef.h を誤って優先し `__darwin_wint_t` 誤エラーが出る）。GCC のメジャーアップデート時（17など）は `.clangd` 内の `/c++/16` パスの更新が必要
- `contests/**/tests/`（サンプル）とビルド成果物は gitignore 済み
- oj は Python 3.12+ の distutils 問題のため GitHub master 版 (12.x) を pipx でインストールしてある

## トラブルシューティング

- **`fatal error: _bounds.h: No such file or directory`**: Homebrew GCC のビルド時SDKとローカルSDKの不整合が原因。
  `.../gcc/16/include-fixed/_stdio.h` を `_stdio.h.bak` にリネームすると直る（適用済み）。
  `brew upgrade gcc` で復活する可能性があるので、再発したら同じ対処をする:
  ```bash
  cd /usr/local/Cellar/gcc/*/lib/gcc/current/gcc/x86_64-apple-darwin24/*/include-fixed && mv _stdio.h _stdio.h.bak
  ```
  根本解決は Command Line Tools を 16.4 以降（SDK 15.4+）に更新すること。
