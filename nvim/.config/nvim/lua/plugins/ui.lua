return {
  {
    "folke/snacks.nvim",
    opts = {
      -- 1. エクスプローラー自体のデフォルト設定（起動時などに適用）
      explorer = {
        hidden = true, -- ドットファイルを表示
        ignored = true, -- gitignoreされたファイルを表示
        layout = {
          position = "left", -- ここが float だと移動が難しくなります
        },
      },
      -- 2. ピッカー（検索画面）としてのエクスプローラー設定
      picker = {
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
          },
        },
      },
    },
  },
}
