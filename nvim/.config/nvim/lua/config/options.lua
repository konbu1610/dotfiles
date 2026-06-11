-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- タブ幅を4スペースに設定
vim.opt.shiftwidth = 2 -- 自動インデントの幅
vim.opt.tabstop = 2 -- タブ文字が占める幅
vim.opt.expandtab = true -- タブの代わりにスペースを使う
vim.opt.softtabstop = 2 -- 編集中のタブの挙動を4スペース分にする

-- 競プロ用設定
local function open_wezterm_tab_at_file_dir()
  -- %: 現在のファイルパス
  -- :p: フルパスに展開
  -- :h: ファイル名を除いたディレクトリ部分のみ取得
  local dir = vim.fn.expand("%:p:h")

  -- ディレクトリが空（ファイルを開いていない状態など）の場合は、通常のCWDを使う
  if dir == "" or dir == "." then
    dir = vim.fn.getcwd()
  end

  vim.fn.jobstart(
    { "wezterm", "cli", "split-pane", "--horizontal", "--percent", "30", "--cwd", dir },
    { detach = true }
  )
end

local function toggle_wezterm_terminal()
  -- 1. 右側にペインがあるか確認
  local handle = io.popen("wezterm cli get-pane-direction right")
  local right_pane_id = handle:read("*a"):gsub("%s+", "")
  handle:close()

  if right_pane_id ~= "" then
    -- 2. 右側にペインがあれば、そのペインを閉じる
    vim.fn.jobstart({ "wezterm", "cli", "kill-pane", "--pane-id", right_pane_id }, { detach = true })
  else
    -- 3. 右側にペインがなければ、30%の幅で新しく開く
    local dir = vim.fn.expand("%:p:h")
    if dir == "" or dir == "." then
      dir = vim.fn.getcwd()
    end

    vim.fn.jobstart({
      "wezterm",
      "cli",
      "split-pane",
      "--horizontal",
      "--percent",
      "30",
      "--cwd",
      dir,
    }, { detach = true })
  end
end

-- キーマッピング（お好みのキーに変更してください）
vim.keymap.set("n", "<leader>t", toggle_wezterm_terminal, { desc = "Open WezTerm tab at current file's directory" })

local function move_to_problem(problem_label)
  -- 1. 現在のファイルパスからベースディレクトリ（abcXXXなど）とファイル名を取得
  -- 例: .../abcXXX/a/main.cpp -> .../abcXXX と main.cpp
  local current_file = vim.fn.expand("%:p")
  local current_filename = vim.fn.expand("%:t")
  if current_filename == "" then
    current_filename = "main.cpp"
  end
  local base_dir = vim.fn.fnamemodify(current_file, ":h:h")

  -- 2. 移動先のディレクトリとファイルパスを作成
  local target_dir = base_dir .. "/" .. problem_label
  local target_file = target_dir .. "/" .. current_filename

  -- 3. Neovimでファイルを開く（ファイルが存在する場合）
  if vim.fn.filereadable(target_file) == 1 then
    vim.cmd("edit " .. target_file)
  else
    print("Error: " .. target_file .. " が見つかりません。")
    return
  end

  -- 4. WezTermの隣のペインのディレクトリを同期させる
  local my_pane = os.getenv("WEZTERM_PANE")
  if my_pane then
    -- 右隣のペインIDを取得（右になければ下を探す）
    local handle = io.popen("wezterm cli get-pane-direction right")
    local target_pane = handle:read("*a"):gsub("%s+", "")
    handle:close()

    if target_pane == "" then
      handle = io.popen("wezterm cli get-pane-direction down")
      target_pane = handle:read("*a"):gsub("%s+", "")
      handle:close()
    end

    -- 隣のペインが存在すれば、cdコマンドを送信して実行(\n)させる
    if target_pane ~= "" then
      -- \r を末尾に付けることで Enter キーをエミュレートします
      local full_command = "cd " .. target_dir .. "\r"

      vim.fn.jobstart({
        "wezterm",
        "cli",
        "send-text",
        "--pane-id",
        target_pane,
        "--no-paste", -- ペーストモードを回避して確実に実行
        full_command,
      }, { detach = true })
    end
  end
end

-- コマンドとして登録 (:Go b で移動可能に)
vim.api.nvim_create_user_command("Go", function(opts)
  move_to_problem(opts.args)
end, { nargs = 1 })

-- 次の問題へ（a -> b, b -> c）
vim.keymap.set("n", "<leader>gn", function()
  local current_prob = vim.fn.expand("%:p:h:t") -- 現在のディレクトリ名（aなど）
  local next_prob = string.char(string.byte(current_prob) + 1)
  move_to_problem(next_prob)
end, { desc = "Go to next problem" })

-- 型推論（Inlay Hints）をデフォルトで有効化する
vim.lsp.inlay_hint.enable(true)

-- C/C++ のファイルはデフォルトで型表示（Inlay Hints）をオフにする
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local bufnr = args.buf
    local ft = vim.bo[bufnr].filetype
    if ft == "cpp" or ft == "c" or ft == "hpp" or ft == "h" then
      vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
    end
  end,
})
