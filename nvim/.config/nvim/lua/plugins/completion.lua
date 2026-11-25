return {
  {
    "L3MON4D3/LuaSnip",
    dependencies = { "rafamadriz/friendly-snippets" },

    config = function(_, opts)
      local ls = require("luasnip")
      -- VSCode形式の構文解析機
      local parse_snippet = require("luasnip.util.parser").parse_snippet

      ls.setup(opts)

      -- 1. 標準スニペットの読み込み
      require("luasnip.loaders.from_vscode").lazy_load()

      -----------------------------------------------------------
      -- 2. プロジェクト用スニペット (.vscode/*.json) の読み込み
      -----------------------------------------------------------
      local vscode_dir = vim.fn.getcwd() .. "/.vscode"

      if vim.fn.isdirectory(vscode_dir) == 1 then
        -- ★ 共通の読み込み・登録関数
        local function load_vscode_snippets(file_path, force_lang)
          -- ファイル読み込み
          local content_lines = vim.fn.readfile(file_path)
          if type(content_lines) ~= "table" then
            return
          end
          local content = table.concat(content_lines, "\n")

          -- JSONデコード (失敗したら無視)
          local ok, json_data = pcall(vim.json.decode, content)
          if not (ok and json_data and type(json_data) == "table") then
            return
          end

          -- 言語ごとにスニペットを一時保存
          local snippets_by_lang = {}

          -- JSON内の各要素を走査
          for _, item in pairs(json_data) do
            -- 【重要】itemがテーブル(オブジェクト)でない場合は即座にスキップ
            -- これにより "version": "2.0" などの文字列データによるエラーを完全に防ぐ
            if type(item) == "table" then
              -- prefixとbodyがある場合のみ有効なスニペットとみなす
              if item.prefix and item.body then
                -- A. 対象言語の決定
                local target_langs = {}
                if force_lang then
                  -- ファイル名指定がある場合 (cpp.jsonなど)
                  table.insert(target_langs, force_lang)
                else
                  -- scope指定がある場合 (my.code-snippetsなど)
                  if item.scope and type(item.scope) == "string" and item.scope ~= "" then
                    local scopes = vim.split(item.scope, ",", { trimempty = true })
                    for _, s in ipairs(scopes) do
                      table.insert(target_langs, vim.trim(s))
                    end
                  else
                    -- scopeがない場合は全言語 (all)
                    table.insert(target_langs, "all")
                  end
                end

                -- B. スニペット本体のパース
                local prefixes = type(item.prefix) == "table" and item.prefix or { item.prefix }
                local body = type(item.body) == "table" and table.concat(item.body, "\n") or item.body

                -- C. 解析結果をリストに追加
                for _, lang in ipairs(target_langs) do
                  if not snippets_by_lang[lang] then
                    snippets_by_lang[lang] = {}
                  end
                  -- 解析実行 (エラーが起きても全体を止めないようpcall推奨だが、ここでは簡略化)
                  local snip_obj = parse_snippet(prefixes, body)
                  -- ※ parse_snippetの第一引数は文字列かリストを受け取れるが
                  --    バージョンによっては文字列のみの場合があるためループで回すのが安全
                  for _, trig in ipairs(prefixes) do
                    table.insert(snippets_by_lang[lang], parse_snippet(trig, body))
                  end
                end
              end
            end
          end

          -- D. LuaSnipに一括登録
          for lang, snips in pairs(snippets_by_lang) do
            ls.add_snippets(lang, snips)
          end
        end

        -- === ファイル走査と読み込み実行 ===

        -- 設定ファイルなどスニペットではない除外リスト
        local ignore_files = {
          ["settings"] = true,
          ["tasks"] = true,
          ["launch"] = true,
          ["extensions"] = true,
          ["c_cpp_properties"] = true,
          ["compile_commands"] = true,
        }

        -- パターン1: *.json (ファイル名 = 言語)
        local json_files = vim.fn.glob(vscode_dir .. "/*.json", false, true)
        for _, file_path in ipairs(json_files) do
          local lang = vim.fn.fnamemodify(file_path, ":t:r")
          if not ignore_files[lang] then
            load_vscode_snippets(file_path, lang)
          end
        end

        -- パターン2: *.code-snippets (scopeから言語推測)
        local code_snippet_files = vim.fn.glob(vscode_dir .. "/*.code-snippets", false, true)
        for _, file_path in ipairs(code_snippet_files) do
          load_vscode_snippets(file_path, nil)
        end
      end
      -----------------------------------------------------------

      -- 3. 手動設定の el
      ls.add_snippets("cpp", {
        ls.snippet("el", { ls.text_node([["\n"]]) }),
        ls.snippet("elf", { ls.text_node([["\n" << flush;]]) }),
        ls.snippet("oa", {
          ls.text_node("cout << "),
          ls.insert_node(1, "ans"), -- カーソルがここに合い、"ans"が選択状態になる
          ls.text_node([[ << "\n";]]),
        }),
      })
    end,
  },

  -- blink.cmp
  {
    "saghen/blink.cmp",
    opts = {
      snippets = { preset = "luasnip" },
      sources = {
        default = { "snippets", "lsp", "path", "buffer" },
      },
      completion = {
        menu = { border = "rounded" },
        documentation = {
          window = { border = "rounded" },
        },
      },
      signature = {
        window = { border = "rounded" },
      },
      keymap = {
        preset = "default",
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "snippet_backward", "fallback" },
        ["<C-j>"] = { "select_next", "fallback" },
        ["<C-k>"] = { "select_prev", "fallback" },
        ["<C-l>"] = { "show", "show_documentation", "hide_documentation" },
      },
    },
  },
}
