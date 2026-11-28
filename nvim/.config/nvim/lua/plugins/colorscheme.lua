return {
  -- 例：Catppuccinを追加する場合
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    lazy = false,
    opts = {
      -- 非アクティブな分割ウィンドウを少し暗くしてメリハリをつける
      dim_inactive = {
        enabled = true,
        shade = "dark",
        percentage = 0.2,
      },
      integrations = {
        colorful_winsep = {
          enabled = true,
          color = "lavender", -- Catppuccin Mocha に馴染む上品なアクセント色
        },
        dropbar = {
          enabled = true,
          color_mode = true, -- パンくずリストのシンボルをカラフルに表示
        },
        rainbow_delimiters = true,
        snacks = {
          enabled = true,
          indent_scope_color = "lavender", -- 現在のインデントスコープをアクセント色で強調
        },
      },
      custom_highlights = function(colors)
        return {
          -- 現在行の行番号を太字＋アクセントカラーで強調
          CursorLineNr = { fg = colors.peach, style = { "bold" } },
          -- 120文字目の桁ガイド線を目立ちすぎない極薄ラインに
          VirtColumn = { fg = colors.surface0 },
        }
      end,
    },
  },
  { "craftzdog/solarized-osaka.nvim", lazy = false, priority = 1000, opts = {} },
  { "rebelot/kanagawa.nvim", lazy = false, priority = 1000, opts = {} },
  { "folke/tokyonight.nvim", lazy = false, priority = 1000, opts = {} },

  -- LazyVimにこのテーマを使うよう指示
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin-mocha",
      -- colorscheme = "solarized-osaka",
      -- colorscheme = "kanagawa",
      -- colorscheme = "kanagawa-dragon",
      -- colorscheme = "tokyonight",
    },
  },
}
