-- ============================================================================
-- ターミナル表示・連携モジュール (Ghostty / WezTerm 共通管理)
-- ============================================================================
local M = {}

local last_target_dir = nil

-- 現在編集中のファイルを自動保存し、そのディレクトリパスを返す共通関数
local function prepare_editor_and_get_dir()
  if vim.fn.mode() == "i" then
    vim.cmd("stopinsert")
  end

  if vim.bo.buftype == "" and vim.fn.expand("%") ~= "" then
    local dir = vim.fn.expand("%:p:h")
    if dir ~= "" and vim.fn.isdirectory(dir) == 1 then
      last_target_dir = dir
    end
    if vim.bo.modified then
      vim.cmd("silent! update")
    end
  end

  return last_target_dir or vim.fn.getcwd()
end

-- ============================================================================
-- 1. Ghostty / Neovim内蔵ターミナル (Snacks.terminal) 設定
-- ============================================================================

local function set_snacks_terminal_layout(term, fullscreen)
  if fullscreen then
    term.opts.position = "float"
    term.opts.width = 0
    term.opts.height = 0
    term.opts.border = "none"
    term.opts.backdrop = false
  else
    term.opts.position = "right"
    term.opts.width = 0.3
  end
end

local function open_or_get_snacks_terminal(target_dir, fullscreen)
  local win_opts = fullscreen
      and {
        position = "float",
        width = 0,
        height = 0,
        border = "none",
        backdrop = false,
      }
    or {
      position = "right",
      width = 0.3,
    }

  win_opts.keys = {
    term_close_dj = { "<D-j>", "hide", desc = "Hide Terminal", mode = "t" },
    term_zoom_dj = {
      "<D-J>",
      function()
        M.toggle_fullscreen()
      end,
      desc = "Toggle Fullscreen Terminal",
      mode = "t",
    },
  }

  local term, created = Snacks.terminal.get(nil, {
    cwd = target_dir,
    win = win_opts,
  })
  if term and not created then
    set_snacks_terminal_layout(term, fullscreen)
    term:show()
    term:focus()
  end
  return term
end

--- Cmd+j (<D-j>): 右側(30%)でターミナルを表示 / 表示中(分割・全画面問わず)なら隠す
function M.toggle_right()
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

  local target_dir = prepare_editor_and_get_dir()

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

  open_or_get_snacks_terminal(target_dir, false)
end

--- Cmd+Shift+j (<D-J>): 全画面でターミナルを表示 / 全画面表示中なら右側(30%)に戻す
function M.toggle_fullscreen()
  local open_terms = vim.tbl_filter(function(t)
    return t:valid()
  end, Snacks.terminal.list())

  -- ターミナル内にフォーカスがある場合、そのターミナルの 全画面 ⇄ 右側(30%) を切り替える
  if vim.bo.buftype == "terminal" then
    for _, t in ipairs(open_terms) do
      if t.buf == vim.api.nvim_get_current_buf() then
        local is_fullscreen = (t.opts.position == "float")
        t:hide()
        set_snacks_terminal_layout(t, not is_fullscreen)
        t:show()
        t:focus()
        return
      end
    end
  end

  local target_dir = prepare_editor_and_get_dir()

  -- 同じディレクトリのターミナルが既に表示中なら 全画面 ⇄ 右側(30%) を切り替える
  for _, t in ipairs(open_terms) do
    local term_cwd = vim.b[t.buf].snacks_terminal and vim.b[t.buf].snacks_terminal.cwd
    if term_cwd == target_dir then
      local is_fullscreen = (t.opts.position == "float")
      t:hide()
      set_snacks_terminal_layout(t, not is_fullscreen)
      t:show()
      t:focus()
      return
    end
  end

  -- 他のディレクトリのターミナルが表示されていたら閉じる
  for _, t in ipairs(open_terms) do
    t:hide()
  end

  open_or_get_snacks_terminal(target_dir, true)
end

-- ============================================================================
-- 2. WezTerm ペイン連携 & 競技プログラミング用ディレクトリ移動
-- ============================================================================

--- WezTermの右ペイン(30%)をトグル開閉する
function M.toggle_wezterm_pane()
  local handle = io.popen("wezterm cli get-pane-direction right")
  if not handle then
    return
  end
  local right_pane_id = handle:read("*a"):gsub("%s+", "")
  handle:close()

  if right_pane_id ~= "" then
    vim.fn.jobstart({ "wezterm", "cli", "kill-pane", "--pane-id", right_pane_id }, { detach = true })
  else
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

--- 競技プログラミング用: 指定した問題ラベル(a, b, c...)のディレクトリへ移動しターミナルも同期する
function M.move_to_problem(problem_label)
  local current_file = vim.fn.expand("%:p")
  local current_filename = vim.fn.expand("%:t")
  if current_filename == "" then
    current_filename = "main.cpp"
  end
  local base_dir = vim.fn.fnamemodify(current_file, ":h:h")

  local target_dir = base_dir .. "/" .. problem_label
  local target_file = target_dir .. "/" .. current_filename

  if vim.fn.filereadable(target_file) == 1 then
    vim.cmd("edit " .. target_file)
  else
    print("Error: " .. target_file .. " が見つかりません。")
    return
  end

  -- WezTerm環境の場合: 隣のペインのディレクトリも自動で cd 同期する
  local my_pane = os.getenv("WEZTERM_PANE")
  if my_pane then
    local handle = io.popen("wezterm cli get-pane-direction right")
    local target_pane = handle and handle:read("*a"):gsub("%s+", "") or ""
    if handle then
      handle:close()
    end

    if target_pane == "" then
      handle = io.popen("wezterm cli get-pane-direction down")
      target_pane = handle and handle:read("*a"):gsub("%s+", "") or ""
      if handle then
        handle:close()
      end
    end

    if target_pane ~= "" then
      local full_command = "cd " .. target_dir .. "\r"
      vim.fn.jobstart({
        "wezterm",
        "cli",
        "send-text",
        "--pane-id",
        target_pane,
        "--no-paste",
        full_command,
      }, { detach = true })
    end
  end
end

--- 競技プログラミング用: 次の問題ディレクトリへ移動する (a -> b, b -> c)
function M.next_problem()
  local current_prob = vim.fn.expand("%:p:h:t")
  local next_prob = string.char(string.byte(current_prob) + 1)
  M.move_to_problem(next_prob)
end

return M
