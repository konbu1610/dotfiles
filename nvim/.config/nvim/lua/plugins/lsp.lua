return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "saghen/blink.cmp",
  },
  config = function()
    local lspconfig = require("lspconfig")

    -- clangd の設定
    lspconfig.clangd.setup({
      cmd = {
        "clangd",
        "--query-driver=/opt/homebrew/bin/g++-15", -- システムのヘッダを見つけるために必須
        "--header-insertion=never", -- 補完時に勝手に include を追加させない（競プロで便利）
        "--background-index",
        "--clang-tidy",
      },
      root_dir = require("lspconfig.util").root_pattern(".clangd", ".git"),
    })

    -- 他の LSP (pyright, tsserver等) の設定が続く...
  end,
}
