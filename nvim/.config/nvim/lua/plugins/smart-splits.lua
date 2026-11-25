return {
  "smart-splits-nvim/smart-splits.nvim",
  lazy = false,
  dependencies = {
    "smart-splits-nvim/backend-wezterm",
  },
  opts = {
    mux = {
      backend = "smart-splits-backend-wezterm",
      -- Ghostty など WezTerm 以外の端末で起動した際に警告を出さない
      warn_if_unusable = false,
    },
    move = {
      -- v3 で snacks explorer (zindex < 50 のサイドバー型フロート) はネイティブ対応されたため、
      -- 以前の at_edge カスタム関数は不要になりました
      at_edge = "stop",
    },
  },
}
