local width = vim.fn.has("mac") == 1 and 40 or 30

return {
  {
    "folke/snacks.nvim",
    opts = {
      -- 1. エクスプローラー自体のデフォルト設定（起動時などに適用）
      explorer = {
        hidden = true, -- ドットファイルを表示
        ignored = true, -- gitignoreされたファイルを表示
        layout = {
          layout = {
            position = "left", -- ここが float だと移動が難しくなります
            width = width, -- OSに応じた幅を設定（Mac: 40, Linux: 30）
          },
        },
      },
      -- 2. ピッカー（検索画面）としてのエクスプローラー設定
      picker = {
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
            layout = {
              layout = {
                position = "left",
                width = width,
              },
            },
          },
        },
      },
      -- 3. 各種フローティングウィンドウの枠線を角丸に統一
      styles = {
        float = { border = "rounded" },
        notification = { border = "rounded" },
        notification_history = { border = "rounded" },
      },
      -- 4. インデントガイド＆現在のスコープを角丸チャンク線で静かに強調
      indent = {
        indent = {
          char = "│",
        },
        animate = {
          enabled = false, -- アニメーションを抑えて静かに表示
        },
        scope = {
          enabled = true,
          only_current = true,
        },
        chunk = {
          enabled = true,
          only_current = true,
          char = {
            corner_top = "╭",
            corner_bottom = "╰",
            horizontal = "─",
            vertical = "│",
            arrow = "─",
          },
        },
      },
    },
  },
  -- LSPホバー・シグネチャヘルプに角丸枠線を付与 + jdtlsの頻繁な進捗通知を非表示
  {
    "folke/noice.nvim",
    opts = function(_, opts)
      opts.presets = opts.presets or {}
      opts.presets.lsp_doc_border = true
      opts.routes = opts.routes or {}
      table.insert(opts.routes, {
        filter = {
          event = "lsp",
          kind = "progress",
          cond = function(message)
            local progress = vim.tbl_get(message.opts, "progress")
            if not progress or progress.client ~= "jdtls" then
              return false
            end
            local text = ((progress.title or "") .. " " .. (progress.message or "")):lower()
            return text:find("publish%s*diagnostics") ~= nil
              or text:find("validate%s*documents") ~= nil
              or text:find("building") ~= nil
          end,
        },
        opts = { skip = true },
      })
    end,
  },
  -- キーマップガイド (which-key) の枠線を角丸に設定
  {
    "folke/which-key.nvim",
    opts = {
      win = {
        border = "rounded",
      },
    },
  },
  -- Mason パッケージマネージャの枠線を角丸に設定
  {
    "mason-org/mason.nvim",
    opts = {
      ui = {
        border = "rounded",
      },
    },
  },
  -- Git hunk プレビューの枠線を角丸に設定
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      preview_config = {
        border = "rounded",
      },
    },
  },
  -- DAP UI のフローティングウィンドウ枠線を角丸に設定
  {
    "rcarriga/nvim-dap-ui",
    optional = true,
    opts = {
      floating = {
        border = "rounded",
      },
    },
  },
  -- アクティブウィンドウの分割線をアクセントカラー＋角丸で強調
  {
    "nvim-zh/colorful-winsep.nvim",
    event = { "WinLeave" },
    opts = {
      border = "rounded",
      excluded_ft = {
        "lazy",
        "mason",
        "snacks_dashboard",
        "snacks_picker_list",
        "snacks_explorer",
        "Trouble",
        "qf",
      },
      animate = {
        enabled = false, -- アニメーションを無効化して静かに切り替え
      },
    },
  },
  -- 右端にスクロールバー＆診断・Git変更・検索ヒットのインジケータを表示
  {
    "lewis6991/satellite.nvim",
    opts = {
      current_only = false,
      winblend = 50,
      zindex = 40,
      width = 2,
      excluded_filetypes = {
        "snacks_dashboard",
        "snacks_picker_list",
        "snacks_explorer",
        "lazy",
        "mason",
        "noice",
        "notify",
        "trouble",
      },
      handlers = {
        cursor = { enable = true },
        search = { enable = true },
        diagnostic = { enable = true },
        gitsigns = { enable = true },
        marks = { enable = true, show_builtins = false },
      },
    },
  },
  -- 入れ子の括弧 () {} [] を階層ごとに色分け
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = { "BufReadPost", "BufNewFile" },
    submodules = false,
  },
  -- 120文字目に主張しすぎない細い桁ガイド線を表示
  {
    "lukas-reineke/virt-column.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      char = "▕",
      virtcolumn = "120",
      exclude = {
        filetypes = {
          "help",
          "snacks_dashboard",
          "snacks_picker_list",
          "snacks_explorer",
          "lazy",
          "mason",
          "noice",
          "notify",
          "trouble",
          "markdown",
        },
        buftypes = {
          "nofile",
          "terminal",
          "prompt",
          "quickfix",
        },
      },
    },
  },
  -- 大きくジャンプした時だけカーソルを見失わないよう控えめな残像を表示
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    opts = {
      stiffness = 0.85,
      trailing_stiffness = 0.65,
      damping = 0.95,
      distance_stop_animating = 0.5,
      smear_between_neighbor_lines = false, -- 上下1行移動では残像を出さない
      smear_insert_mode = false, -- 入力中はオフにして邪魔にならないようにする
    },
  },
  -- ウィンドウ上部にパンくずリスト（ファイル > 構造体 > 関数）を表示
  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      {
        "<leader>;",
        function()
          require("dropbar.api").pick()
        end,
        desc = "Pick symbols in winbar (dropbar)",
      },
      {
        "[;",
        function()
          require("dropbar.api").goto_context_start()
        end,
        desc = "Go to start of current context",
      },
      {
        "];",
        function()
          require("dropbar.api").select_next_context()
        end,
        desc = "Select next context",
      },
    },
    opts = {
      menu = {
        win_configs = {
          border = "rounded", -- ドロップダウンメニューも角丸枠線に統一
        },
      },
    },
  },
}
