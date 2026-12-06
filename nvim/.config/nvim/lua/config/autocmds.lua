-- ============================================================================
-- 自動実行イベント設定 (Autocmds)
-- ※ 基本オプションは lua/config/options.lua
-- ※ キーマップは lua/config/keymaps.lua
-- ※ ターミナル連携・競プロ移動は lua/config/terminal.lua
-- ============================================================================

-- 1. ターミナルに現在のファイルのディレクトリを通知する (OSC 7)
vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
  desc = "Notify terminal of current file directory via OSC 7",
  callback = function()
    local dir = vim.fn.expand("%:p:h")
    if dir ~= "" and vim.fn.isdirectory(dir) == 1 then
      local osc7 = string.format("\027]7;file://localhost%s\007", dir)
      io.write(osc7)
    end
  end,
})

-- 2. :q で終了する際、残っているターミナルジョブを自動で閉じて E948 / E676 エラーを防ぐ
vim.api.nvim_create_autocmd({ "QuitPre", "ExitPre" }, {
  desc = "Auto-close running terminal buffers when quitting the last editor window",
  callback = function()
    local cur_win = vim.api.nvim_get_current_win()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if win ~= cur_win then
        local cfg = vim.api.nvim_win_get_config(win)
        local buf = vim.api.nvim_win_get_buf(win)
        if cfg.relative == "" and vim.bo[buf].buftype == "" then
          return -- 他にまだ通常のファイル編集ウィンドウが残っている場合は終了しない
        end
      end
    end
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_valid(b) and vim.bo[b].buftype == "terminal" then
        pcall(vim.api.nvim_buf_delete, b, { force = true })
      end
    end
  end,
})

-- 3. C/C++・Java・Markdown ファイルのインデント幅を 4 スペースに設定
vim.api.nvim_create_autocmd("FileType", {
  desc = "Set 4-space indentation for C/C++, Java, and Markdown files",
  pattern = { "cpp", "c", "hpp", "h", "java", "markdown", "markdown.mdx" },
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
  end,
})

-- 4. C/C++ ファイルはデフォルトで型表示（Inlay Hints）をオフにする
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "Disable Inlay Hints for C/C++ files by default",
  callback = function(args)
    local bufnr = args.buf
    local ft = vim.bo[bufnr].filetype
    if ft == "cpp" or ft == "c" or ft == "hpp" or ft == "h" then
      vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
    end
  end,
})
