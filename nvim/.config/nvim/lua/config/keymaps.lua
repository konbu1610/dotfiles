-- ============================================================================
-- キーマップ・コマンド定義一覧 (Keymaps & User Commands)
-- ※ 基本オプションは lua/config/options.lua
-- ※ 自動実行イベントは lua/config/autocmds.lua
-- ※ ターミナル・競プロ移動の実装本体は lua/config/terminal.lua
-- ============================================================================

local terminal = require("config.terminal")
local ss = require("smart-splits")

-- ----------------------------------------------------------------------------
-- 1. 基本編集・入力補助
-- ----------------------------------------------------------------------------
-- 挿入モードで jj を入力すると Esc と同じ挙動にする
vim.keymap.set("i", "jj", "<Esc>", { desc = "Escape insert mode" })

-- 数値のインクリメント / デクリメント
vim.keymap.set("n", "+", "<C-a>", { desc = "Increment number" })
vim.keymap.set("n", "-", "<C-x>", { desc = "Decrement number" })

-- コメントアウト
vim.keymap.set("n", "<leader>cc", "V<leader>gc", {
  remap = true,
  desc = "Line comment (via Visual mode)",
})
vim.keymap.set("v", "<leader>cc", "<leader>gc", {
  remap = true,
  desc = "Comment out selection",
})

-- 全選択（Command+A のような挙動）
vim.keymap.set("n", "<leader>va", "ggVG", { desc = "Select all" })

-- ----------------------------------------------------------------------------
-- 2. ウィンドウ / ペイン移動 (smart-splits.nvim)
-- ----------------------------------------------------------------------------
vim.keymap.set("n", "<C-h>", ss.move_cursor_left, { desc = "Move to left pane" })
vim.keymap.set("n", "<C-j>", ss.move_cursor_down, { desc = "Move to lower pane" })
vim.keymap.set("n", "<C-k>", ss.move_cursor_up, { desc = "Move to upper pane" })
vim.keymap.set("n", "<C-l>", ss.move_cursor_right, { desc = "Move to right pane" })

-- ----------------------------------------------------------------------------
-- 3. ターミナル表示・連携 (実装: lua/config/terminal.lua)
-- ----------------------------------------------------------------------------
-- [Ghostty / Neovim内蔵ターミナル]
-- Command+j (<D-j>): 右側(30%)でターミナルをトグル表示
-- Command+Shift+j (<D-J>): 全画面(100%)でターミナルを表示 / 右側(30%)と切り替え
vim.keymap.set({ "n", "v", "i", "t" }, "<D-j>", terminal.toggle_right, { desc = "Toggle right terminal (30%)" })
vim.keymap.set({ "n", "v", "i", "t" }, "<D-J>", terminal.toggle_fullscreen, { desc = "Toggle fullscreen terminal" })

-- [WezTerm 専用] (※WezTerm 側では wezterm/keybinds.lua の Cmd+j / Cmd+Shift+j でも動作します)
vim.keymap.set("n", "<leader>t", terminal.toggle_wezterm_pane, { desc = "Toggle WezTerm right pane" })

-- ----------------------------------------------------------------------------
-- 4. 競技プログラミング用ショートカット (実装: lua/config/terminal.lua)
-- ----------------------------------------------------------------------------
-- :Go <問題ラベル> (例: :Go b) で対象問題のファイルへ移動＆ターミナルのディレクトリ同期
vim.api.nvim_create_user_command("Go", function(opts)
  terminal.move_to_problem(opts.args)
end, { nargs = 1, desc = "Move to competitive programming problem directory" })

-- 次の問題へ移動 (a -> b, b -> c)
vim.keymap.set("n", "<leader>gn", terminal.next_problem, { desc = "Go to next problem" })

-- ----------------------------------------------------------------------------
-- 5. UI・表示切り替え
-- ----------------------------------------------------------------------------
-- 背景透過を切り替えるトグル設定 (<leader>ut)
Snacks.toggle
  .new({
    id = "transparency",
    name = "Background Transparency",
    get = function()
      local hl = vim.api.nvim_get_hl(0, { name = "Normal" })
      return hl.bg == nil
    end,
    set = function(state)
      if state then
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
        vim.cmd("colorscheme " .. (vim.g.colors_name or "tokyonight"))
      end
    end,
  })
  :map("<leader>ut")
