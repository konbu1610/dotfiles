-- ============================================================================
-- 基本オプション設定 (Options)
-- ※ キーマップは lua/config/keymaps.lua
-- ※ 自動実行イベントは lua/config/autocmds.lua
-- ※ ターミナル連携・競プロ移動は lua/config/terminal.lua
-- ============================================================================

-- インデント設定（デフォルト: 2スペース / C,C++,Markdownは autocmds.lua で4スペースに設定）
vim.opt.shiftwidth = 2 -- 自動インデントの幅
vim.opt.tabstop = 2 -- タブ文字が占める幅
vim.opt.expandtab = true -- タブの代わりにスペースを使う
vim.opt.softtabstop = 2 -- 編集中のタブの挙動

-- 型推論（Inlay Hints）をデフォルトで有効化（C,C++は autocmds.lua で無効化）
vim.lsp.inlay_hint.enable(true)

-- フローティングウィンドウのデフォルト枠線を角丸に統一 (Neovim 0.11+)
if vim.fn.exists("+winborder") == 1 then
  vim.opt.winborder = "rounded"
end

-- 診断フロートの枠線を角丸に設定
vim.diagnostic.config({
  float = {
    border = "rounded",
  },
})

-- 空行の ~ を消し、ウィンドウ分割線を滑らかな罫線に整える
vim.opt.fillchars:append({
  eob = " ",
  horiz = "─",
  horizup = "┴",
  horizdown = "┬",
  vert = "│",
  vertleft = "┤",
  vertright = "├",
  verthoriz = "┼",
})

-- 上部のパンくずリスト (dropbar.nvim) と重複するため、Lualine の trouble シンボル表示を無効化
vim.g.trouble_lualine = false
