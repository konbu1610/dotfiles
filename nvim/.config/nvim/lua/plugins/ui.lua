local width = vim.fn.has("mac") == 1 and 40 or 30

return {
  {
    "folke/snacks.nvim",
    opts = {
      -- 1. エクスプローラー自体のデフォルト設定（起動時などに適用）
      explorer = {
        hidden = true, -- ドットファイルを表示
        ignored = true, -- gitignoreされたファイルを表示
        layout = {
          layout = {
            position = "left", -- ここが float だと移動が難しくなります
            width = width, -- OSに応じた幅を設定（Mac: 40, Linux: 30）
          },
        },
      },
      -- 2. ピッカー（検索画面）としてのエクスプローラー設定
      picker = {
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
            layout = {
              layout = {
                position = "left",
                width = width,
              },
            },
          },
        },
      },
      -- 3. 各種フローティングウィンドウの枠線を角丸に統一
      styles = {
        float = { border = "rounded" },
        notification = { border = "rounded" },
        notification_history = { border = "rounded" },
      },
    },
  },
  -- LSPホバー・シグネチャヘルプに角丸枠線を付与
  {
    "folke/noice.nvim",
    opts = {
      presets = {
        lsp_doc_border = true,
      },
    },
  },
  -- キーマップガイド (which-key) の枠線を角丸に設定
  {
    "folke/which-key.nvim",
    opts = {
      win = {
        border = "rounded",
      },
    },
  },
  -- Mason パッケージマネージャの枠線を角丸に設定
  {
    "mason-org/mason.nvim",
    opts = {
      ui = {
        border = "rounded",
      },
    },
  },
  -- Git hunk プレビューの枠線を角丸に設定
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      preview_config = {
        border = "rounded",
      },
    },
  },
  -- DAP UI のフローティングウィンドウ枠線を角丸に設定
  {
    "rcarriga/nvim-dap-ui",
    optional = true,
    opts = {
      floating = {
        border = "rounded",
      },
    },
  },
}
