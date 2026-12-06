# Neovim & LazyVim チートシート

Neovimの設定（`lua/config/` および `lua/plugins/`）に基づくキーマップやカスタムコマンド、および標準的なLazyVimの主要操作をまとめたチートシートです。

---

## 📌 あなたのカスタム設定・コマンド (Custom Settings & Keymaps)

### 📂 設定ファイルの構成 (`lua/config/`)
| ファイル | 役割・書かれている内容 |
| :--- | :--- |
| **`options.lua`** | インデント幅（2スペース）、Inlay Hints のデフォルト有効化などの基本オプション |
| **`keymaps.lua`** | すべてのカスタムキーマップ・ユーザーコマンド（`:Go` など）の定義一覧 |
| **`autocmds.lua`** | すべての自動実行イベント（OSC 7 通知、`:q` 時のターミナル自動終了、C/C++・Java・Markdown の 4 スペース、C/C++ の Inlay Hints 無効化） |
| **`terminal.lua`** | **Ghostty（Neovim内蔵ターミナル）** と **WezTerm** のターミナル開閉・全画面切り替え・競プロ移動の実装本体 |

### ⌨️ キーマップ・入力補助 (`keymaps.lua`)
* **挿入モード抜ける**: `jj` (挿入モード) $\rightarrow$ `Esc` と同様にノーマルモードに戻る
* **数値の増減**:
  * `+` (ノーマルモード) $\rightarrow$ 数値をインクリメント (`<C-a>`)
  * `-` (ノーマルモード) $\rightarrow$ 数値をデクリメント (`<C-x>`)
* **コメントアウト**:
  * `<leader>cc` (ノーマルモード) $\rightarrow$ 現在の行をコメントアウト
  * `<leader>cc` (ビジュアルモード) $\rightarrow$ 選択した範囲をコメントアウト
* **全選択**:
  * `<leader>va` (ノーマルモード) $\rightarrow$ ファイル全体を選択 (`ggVG`)

### 💻 ターミナル連携 (Ghostty / WezTerm) & ウィンドウ移動 (`keymaps.lua`, `terminal.lua`)
* **ターミナルのトグル・全画面表示 (Ghostty / WezTerm 共通操作)**:
  * **`Cmd + j`** (`<D-j>`) $\rightarrow$ 編集中のファイルを自動保存し、そのファイルのディレクトリで **右側（幅30%）にターミナルを開く** / 既に表示中なら隠す
  * **`Cmd + Shift + j`** (`<D-J>`) $\rightarrow$ **全画面（100%）でターミナルを表示** / 既に全画面なら右側（30%）の分割表示に戻す
  * `<leader>t` (WezTerm専用予備) $\rightarrow$ WezTerm CLI 経由で右ペイン（幅30%）をトグル開閉
* **ウィンドウ/ペイン移動 (`smart-splits.nvim`)**:
  * `<C-h>` $\rightarrow$ 左のウィンドウ/ペインへ移動
  * `<C-j>` $\rightarrow$ 下のウィンドウ/ペインへ移動
  * `<C-k>` $\rightarrow$ 上のウィンドウ/ペインへ移動
  * `<C-l>` $\rightarrow$ 右のウィンドウ/ペインへ移動
* **ディレクトリ自動同期 (OSC 7) (`autocmds.lua`)**:
  * バッファやウィンドウの切り替え（`BufEnter`, `WinEnter`）時に、現在のファイルディレクトリをターミナルに自動で通知します。

### 🏆 競技プログラミング用ショートカット (`keymaps.lua`, `terminal.lua`)
* **問題ディレクトリ移動**:
  * `:Go <問題ラベル>` (例: `:Go b`)
    1. 親ディレクトリにある対象の問題フォルダ (例: `b/main.cpp`) へバッファを切り替えます。
    2. WezTermで開いている隣のペイン（右または下）のカレントディレクトリも同時に自動でその問題フォルダへ `cd` させ同期します。
  * `<leader>gn` $\rightarrow$ 自動で次の問題のディレクトリへ移動します（例: `a/main.cpp` から `b/main.cpp` へ）。

### ⚙️ 言語・その他のカスタム設定
* **インデント設定**:
  * デフォルト: **2スペース** (`tabstop=2`, `shiftwidth=2`, `expandtab`)
  * C / C++ / HPP / H / Java / Markdown ファイル: 自動的に **4スペース** に設定されます。
* **Inlay Hints (型推論・パラメータ名表示)**:
  * デフォルトで有効化されていますが、C/C++ファイル (`c`, `cpp`, `h`, `hpp`) についてはLSPアタッチ時に自動的にオフになります。
* **背景透過切り替え**:
  * `<leader>ut` $\rightarrow$ 背景透過 (Background Transparency) をトグルします。
* **自動整形 (Formatter)**:
  * C/C++: `clang-format`
  * Rust: `rustfmt`
  * `<leader>cf` で手動実行できます。

### ✍️ 複数行の一括加工 (各行を `""` で囲み末尾に `,` を追加)
* **方法1: 置換コマンドを使う場合（最速・推奨）**
  1. `V`（行選択ビジュアルモード）で対象の複数行を選択します。
  2. `:` キーを押し、`s/.*/"&",/` と入力して `Enter` を押します。
     * コマンドラインには `:'<,'>s/.*/"&",/` と表示されます。
* **方法2: 矩形選択（ビジュアルブロック）を使う場合**
  1. **行頭のダブルクオーテーション挿入**: `Ctrl + v` $\rightarrow$ `j` で複数行の行頭を選択 $\rightarrow$ `I` $\rightarrow$ `"` $\rightarrow$ `jj` (または `Esc`)
  2. **行末のダブルクオーテーション・カンマ挿入**: `Ctrl + v` $\rightarrow$ `j` で複数行を選択 $\rightarrow$ `$`（各行の行末まで選択） $\rightarrow$ `A` $\rightarrow$ `",` $\rightarrow$ `jj` (または `Esc`)

---

## 🔍 ファイル・テキスト検索 (File & Text Search)
*LazyVim (Snacks.picker) の主要な検索ショートカットです。*

* **ファイルを探す**:
  * `<leader><space>` または `<leader>ff` $\rightarrow$ プロジェクトルート基準でファイル検索
  * `<leader>fF` $\rightarrow$ 現在の作業ディレクトリ基準でファイル検索
  * `<leader>fr` $\rightarrow$ 最近開いたファイル履歴 (Recent)
* **テキストを検索する (Grep)**:
  * `<leader>sg` $\rightarrow$ プロジェクト全体から文字列を検索 (Live Grep)
  * `<leader>sG` $\rightarrow$ 現在の作業ディレクトリ全体から文字列を検索
  * `<leader>sw` $\rightarrow$ カーソル下の単語をプロジェクト全体から検索
  * `<leader>sb` $\rightarrow$ 現在開いているファイル（バッファ）内を検索
* **ファイラーを開く**:
  * `<leader>e` $\rightarrow$ 左側に Snacks Explorer を開く/閉じる

---

## 📄 ファイル・バッファ管理 (Buffers)

* **バッファ一覧表示**: `<leader>fb` $\rightarrow$ 開いているバッファをリスト表示して選択
* **バッファ切り替え**:
  * `<S-h>` または `[b` $\rightarrow$ 左のバッファ（前のタブ）へ
  * `<S-l>` または `]b` $\rightarrow$ 右のバッファ（次のタブ）へ
* **バッファを閉じる**:
  * `<leader>bd` $\rightarrow$ 現在のバッファを閉じる (画面分割レイアウトは崩さない)
  * `<leader>bD` $\rightarrow$ 現在のバッファを強制終了する

---

## 💡 コーディング・LSP定義ジャンプ (LSP Support)

* **定義ジャンプ**: `gd` $\rightarrow$ カーソル下の関数の定義元へジャンプ
* **参照元検索**: `gr` $\rightarrow$ カーソル下の関数が使われている場所一覧を表示
* **実装ジャンプ**: `gI` $\rightarrow$ インターフェースなどの実装先へジャンプ
* **型定義ジャンプ**: `gy` $\rightarrow$ 変数の型定義へジャンプ
* **ドキュメント表示**: `K` $\rightarrow$ カーソル下のシンボルのホバー情報/ドキュメントを表示
* **リネーム**: `<leader>cr` $\rightarrow$ 変数・関数名をプロジェクト全体で安全にリネーム
* **コードアクション**: `<leader>ca` $\rightarrow$ クイックフィックスやインポートの自動追加などの提案を実行
* **診断 (エラー・警告) 移動**:
  * `]d` $\rightarrow$ 次のエラー・警告へ移動
  * `[d` $\rightarrow$ 前のエラー・警告へ移動
  * `<leader>cd` $\rightarrow$ 現在の行のエラー詳細をポップアップ表示

### ✍️ 補完・スニペット操作 (blink.cmp / LuaSnip)
* **補完決定**: `<CR>` (Enter) $\rightarrow$ 候補を選択・確定
* **候補選択**:
  * `<C-j>` $\rightarrow$ 次の補完候補へ
  * `<C-k>` $\rightarrow$ 前の補完候補へ
* **スニペットジャンプ**:
  * `<Tab>` $\rightarrow$ スニペットの次の入力プレースホルダーへ進む
  * `<S-Tab>` $\rightarrow$ スニペットの前の入力プレースホルダーへ戻る
* **ドキュメント表示**: `<C-l>` $\rightarrow$ 補完の仕様ドキュメントの表示/非表示

### 🔄 囲み文字操作 (mini.surround)
* **囲み文字を追加**: `ys` + `{範囲}` + `{文字}`
  * 例: `ysiw)` $\rightarrow$ カーソル下の単語 (inner word) を `()` で囲む
* **囲み文字を削除**: `ds` + `{文字}`
  * 例: `ds)` $\rightarrow$ 周囲の `()` を削除する
* **囲み文字を変更**: `cs` + `{変更前}` + `{変更後}`
  * 例: `cs)"` $\rightarrow$ 周囲の `()` を `""` に変更する

---

## 🐛 デバッガ (DAP - Debugging)
*デバッグ開始時（`event_initialized`）、Snacks Explorer は自動的に非表示になり、デバッグ終了時に自動で元の幅で復元されます。*

* **ブレークポイント切り替え**: `<leader>db` $\rightarrow$ カーソル行にブレークポイントを設定/解除
* **デバッグ開始/続行**: `<leader>dc` $\rightarrow$ デバッグを開始、または次のブレークポイントまで実行
* **ステップ実行**:
  * `<leader>di` $\rightarrow$ ステップイン (Step Into)
  * `<leader>do` $\rightarrow$ ステップオーバー (Step Over)
  * `<leader>dO` $\rightarrow$ ステップアウト (Step Out)
* **デバッグ終了**: `<leader>dt` $\rightarrow$ デバッガの停止

---

## 🐙 Git 連携

* **LazyGit 起動**: `<leader>gg` $\rightarrow$ Neovim 内で LazyGit ターミナルを表示
* **変更箇所 (Hunk) 移動**:
  * `]g` $\rightarrow$ 次の変更箇所へジャンプ
  * `[g` $\rightarrow$ 前の変更箇所へジャンプ
* **履歴・差分表示**:
  * `<leader>gl` $\rightarrow$ Gitコミット履歴 (Log) の表示
  * `<leader>gd` $\rightarrow$ Git差分 (Diff) の表示

---

## 📝 マークダウン編集 (Markdown Support)

* **プレビュー表示**: `<leader>cp` $\rightarrow$ ブラウザでのリアルタイムプレビューをトグル（開始/停止）
* **リンク・見出し移動 (LSP)**:
  * `gd` $\rightarrow$ リンク（`#見出し` や `file.md`）の上で、その定義元へジャンプ
  * `gr` $\rightarrow$ 見出しの上で、その見出しを参照している箇所一覧を表示
  * `<leader>cr` $\rightarrow$ 見出しの上で、リンク先も含めて安全にリネーム
* **レンダリング表示切り替え**:
  * `:RenderMarkdown toggle` $\rightarrow$ バッファ内の装飾表示をトグル

---

## 🛠️ 各種表示のトグル表示 (`<leader>u...`)

* `<leader>uf` $\rightarrow$ 保存時自動整形 (Format on Save) のトグル
* `<leader>ud` $\rightarrow$ エラー・警告の表示/非表示トグル
* `<leader>ul` $\rightarrow$ 行番号の表示/非表示トグル
* `<leader>uh` $\rightarrow$ Inlay Hints の表示/非表示トグル
