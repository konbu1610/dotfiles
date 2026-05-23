return {
  -- 例：Catppuccinを追加する場合
  { "catppuccin/nvim", name = "catppuccin", priority = 1000, lazy = false },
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
