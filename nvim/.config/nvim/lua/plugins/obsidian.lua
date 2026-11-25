-- Google Driveのパスに含まれるメールアドレス等をGitHubに公開しないため、
-- ワイルドカードでVaultのパスを動的に取得する
local vault_matches = vim.fn.glob("~/Library/CloudStorage/GoogleDrive-*/マイドライブ/obsidian/procon", false, true)
local vault_path = vault_matches[1] or vim.fn.expand("~/obsidian/procon")

return {
  "obsidian-nvim/obsidian.nvim",
  version = "*",
  lazy = true,
  ft = "markdown",
  cmd = {
    "Obsidian",
    "ObsidianOpen",
    "ObsidianNew",
    "ObsidianQuickSwitch",
    "ObsidianFollowLink",
    "ObsidianBacklinks",
    "ObsidianTags",
    "ObsidianToday",
    "ObsidianYesterday",
    "ObsidianTomorrow",
    "ObsidianDailies",
    "ObsidianTemplate",
    "ObsidianSearch",
    "ObsidianLink",
    "ObsidianLinkNew",
    "ObsidianLinks",
    "ObsidianExtractNote",
    "ObsidianWorkspace",
    "ObsidianPasteImg",
    "ObsidianRename",
    "ObsidianToggleCheckbox",
    "ObsidianNewFromTemplate",
    "ObsidianTOC",
  },
  keys = {
    { "<leader>oo", "<cmd>Obsidian quick_switch<cr>", desc = "Obsidian: ノートを検索して開く (QuickSwitch)" },
    { "<leader>os", "<cmd>Obsidian search<cr>", desc = "Obsidian: ノート内を全文検索 (Search)" },
    { "<leader>on", "<cmd>Obsidian new<cr>", desc = "Obsidian: 新規ノート作成 (New)" },
    { "<leader>ot", "<cmd>Obsidian today<cr>", desc = "Obsidian: 今日のデイリーノート (Today)" },
    { "<leader>ob", "<cmd>Obsidian backlinks<cr>", desc = "Obsidian: バックリンク一覧 (Backlinks)" },
    { "<leader>ow", "<cmd>Obsidian workspace<cr>", desc = "Obsidian: ワークスペース切替 (Workspace)" },
  },
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  opts = {
    workspaces = {
      {
        name = "procon",
        path = vault_path,
      },
    },
    -- 新規ノートのファイル名をランダムなIDではなく、指定したタイトル（リンク名）そのままにする
    note_id_func = function(title)
      if title ~= nil and title ~= "" then
        -- ファイル名として使えないスラッシュ等だけハイフンに置換し、日本語や英数字はそのまま使う
        return title:gsub("[/\\:*?\"<>|]", "-")
      else
        -- タイトル未指定の場合は日時をベースにする
        return os.date("%Y-%m-%d-%H%M%S")
      end
    end,
    -- [[リンク名]] を作ったときに [[ID|リンク名]] ではなく [[リンク名]] になるようにする
    wiki_link_func = function(opts)
      return string.format("[[%s]]", opts.label)
    end,
    -- blink.cmp を使った補完を有効化
    completion = {
      nvim_cmp = false,
      blink = true,
      min_chars = 2,
    },
    -- 保存時や新規作成時にフロントマター（プロパティ: id, aliases, tags 等）を自動追加しない
    frontmatter = {
      enabled = false,
    },
    -- LazyVimの render-markdown.nvim と競合しないようにUI機能は無効化
    ui = {
      enable = false,
    },
  },
}
