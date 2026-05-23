-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- WezTermに現在のファイルのディレクトリを通知する autocmd
-- 現在のファイルのディレクトリをWezTermに通知する（標準的な方法）
vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
  callback = function()
    local dir = vim.fn.expand("%:p:h")
    if dir ~= "" and vim.fn.isdirectory(dir) == 1 then
      -- OSC 7: ターミナルにカレントディレクトリを教えるエスケープシーケンス
      -- 形式: \033]7;file://HOSTNAME/PATH\007
      local osc7 = string.format("\027]7;file://localhost%s\007", dir)
      io.write(osc7)
    end
  end,
})

-- C++の保存時に自動整形を行う
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.cpp", "*.h" },
  callback = function()
    vim.lsp.buf.format({ async = false })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "cpp", "c", "hpp", "h" },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
  end,
})
