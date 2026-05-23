return {
  "mrjones2014/smart-splits.nvim",
  lazy = false,
  opts = {
    multiplexer_integration = "wezterm",
    at_edge = function(ctx)
      local ft = vim.bo[ctx.bufnr].filetype
      -- snacks_picker_list を明示的にブロック対象に追加
      if ft == "snacks_picker_list" or ft == "snacks_explorer" then
        return false -- WezTermへは飛ばず、Neovim内の移動を試みる
      end
      return true
    end,
  },
}
