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
  -- 通常バッファで変更があれば自動保存
  if vim.bo.buftype == "" and vim.fn.expand("%") ~= "" and vim.bo.modified then
    vim.cmd("silent! update")
  end

  Snacks.terminal.toggle(nil, {
    win = {
      position = "right",
      width = 0.3,
    },
  })
end

vim.keymap.set({ "n", "v" }, "<leader>j", toggle_right_terminal, { desc = "Toggle right terminal" })
