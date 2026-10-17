-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- 挿入モードで jj を入力すると Esc と同じ挙動にする
vim.keymap.set("i", "jj", "<Esc>", { desc = "Escape insert mode" })

vim.keymap.set("n", "+", "<C-a>")
vim.keymap.set("n", "-", "<C-x>")

local ss = require("smart-splits")
-- Ctrl + hjkl でウィンドウ/ペイン移動
vim.keymap.set("n", "<C-h>", ss.move_cursor_left, { desc = "Move to left pane" })
vim.keymap.set("n", "<C-j>", ss.move_cursor_down, { desc = "Move to lower pane" })
vim.keymap.set("n", "<C-k>", ss.move_cursor_up, { desc = "Move to upper pane" })
vim.keymap.set("n", "<C-l>", ss.move_cursor_right, { desc = "Move to right pane" })



vim.keymap.set("n", "<leader>cc", "V<leader>gc", {
  remap = true,
  desc = "Line comment (via Visual mode)",
})

vim.keymap.set("v", "<leader>cc", "<leader>gc", {
  remap = true,
  desc = "comment out",
})

-- 背景透過を切り替えるトグル設定
Snacks.toggle
  .new({
    id = "transparency",
    name = "Background Transparency",
    get = function()
      -- 現在のNormalハイライトの背景が空（none）かどうかで判定
      local hl = vim.api.nvim_get_hl(0, { name = "Normal" })
      return hl.bg == nil
    end,
    set = function(state)
      if state then
        -- 透過を有効にする
        local groups = {
          "Normal",
          "NormalNC",
          "NormalFloat",
          "Question",
          "SignColumn",
          "StatusLine",
          "StatusLineNC",
          "EndOfBuffer",
          "MsgArea",
          "Pmenu",
          "TelePromptNormal",
          "NeoTreeNormal",
          "NeoTreeNormalNC",
        }
        for _, group in ipairs(groups) do
          vim.api.nvim_set_hl(0, group, { bg = "none", ctermbg = "none" })
        end
      else
        -- 透過を解除（カラースキームを再適用して元の背景に戻す）
        vim.cmd("colorscheme " .. (vim.g.colors_name or "tokyonight"))
      end
    end,
  })
  :map("<leader>ut")

-- 全選択（Command+A のような挙動）
vim.keymap.set("n", "<leader>va", "ggVG", { desc = "Select all" })

-- 右側にトグルターミナルを開く (WezTermでの挙動を再現)
local function toggle_right_terminal()
  -- 現在フォーカスしているバッファがターミナルの場合は閉じる (hide)
  if vim.bo.buftype == "terminal" then
    for _, t in ipairs(Snacks.terminal.list()) do
      if t:valid() and t.buf == vim.api.nvim_get_current_buf() then
        t:hide()
        return
      end
    end
    vim.cmd("hide")
    return
  end

  -- インサートモードから直接押された場合はノーマルモードに戻す
  if vim.fn.mode() == "i" then
    vim.cmd("stopinsert")
  end

  -- 現在編集中のファイルのディレクトリを取得
  local target_dir = nil
  if vim.bo.buftype == "" and vim.fn.expand("%") ~= "" then
    local dir = vim.fn.expand("%:p:h")
    if dir ~= "" and vim.fn.isdirectory(dir) == 1 then
      target_dir = dir
    end
    -- 変更があれば自動保存
    if vim.bo.modified then
      vim.cmd("silent! update")
    end
  end

  target_dir = target_dir or vim.fn.getcwd()

  -- すでに画面上に表示されているターミナルを取得
  local open_terms = vim.tbl_filter(function(t)
    return t:valid()
  end, Snacks.terminal.list())

  -- 同じディレクトリのターミナルが既に表示中なら閉じる (トグル動作)
  for _, t in ipairs(open_terms) do
    local term_cwd = vim.b[t.buf].snacks_terminal and vim.b[t.buf].snacks_terminal.cwd
    if term_cwd == target_dir then
      t:hide()
      return
    end
  end

  -- 他のディレクトリのターミナルが表示されていたら閉じる（右側を1つに保つため）
  for _, t in ipairs(open_terms) do
    t:hide()
  end

  -- 対象ディレクトリのターミナルを開く (またはトグル再表示)
  Snacks.terminal.toggle(nil, {
    cwd = target_dir,
    win = {
      position = "right",
      width = 0.3,
      keys = {
        term_close_dj = { "<D-j>", "hide", desc = "Hide Terminal", mode = "t" },
        term_close_t = { "<C-t>", "hide", desc = "Hide Terminal", mode = "t" },
        term_close_q = { "<C-q>", "hide", desc = "Hide Terminal", mode = "t" },
      },
    },
  })
end

-- Command+j (<D-j>) でどこからでもトグル (ノーマル, ビジュアル, インサート, ターミナル)
vim.keymap.set({ "n", "v", "i", "t" }, "<D-j>", toggle_right_terminal, { desc = "Toggle right terminal" })
vim.keymap.set({ "n", "v", "t" }, "<C-t>", toggle_right_terminal, { desc = "Toggle right terminal" })
vim.keymap.set({ "n", "v" }, "<leader>j", toggle_right_terminal, { desc = "Toggle right terminal" })
vim.keymap.set("t", "<C-q>", toggle_right_terminal, { desc = "Close right terminal" })

-- :q で終了する際、バックグラウンドや右側に残っているターミナルジョブを自動で閉じて E948 / E676 エラーを防ぐ
vim.api.nvim_create_autocmd({ "QuitPre", "ExitPre" }, {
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
    -- 最後の編集ウィンドウを閉じる時は、残っているターミナルバッファを強制終了する
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_valid(b) and vim.bo[b].buftype == "terminal" then
        pcall(vim.api.nvim_buf_delete, b, { force = true })
      end
    end
  end,
})
