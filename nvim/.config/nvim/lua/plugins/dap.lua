return {
  {
    "mfussenegger/nvim-dap",
    config = function()
      -- LazyVim のデフォルトの config 処理を実行します
      if LazyVim.has("mason-nvim-dap.nvim") then
        require("mason-nvim-dap").setup(LazyVim.opts("mason-nvim-dap.nvim"))
      end

      vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })

      for name, sign in pairs(LazyVim.config.icons.dap) do
        sign = type(sign) == "table" and sign or { sign }
        vim.fn.sign_define(
          "Dap" .. name,
          { text = sign[1], texthl = sign[2] or "DiagnosticInfo", linehl = sign[3], numhl = sign[3] }
        )
      end

      local vscode = require("dap.ext.vscode")
      local json = require("plenary.json")
      vscode.json_decode = function(str)
        return vim.json.decode(json.json_strip_comments(str))
      end

      -- カスタムリスナーの設定: デバッグ開始時に snacks.nvim のファイラーを非表示にし、終了時に復元する
      local dap = require("dap")
      local explorer_was_open = false
      local explorer_width = nil

      dap.listeners.after.event_initialized["snacks_explorer_auto_hide"] = function()
        local picker = require("snacks").picker.get({ source = "explorer" })[1]
        if picker then
          explorer_was_open = true

          -- 開いているファイラーの現在のウィンドウ幅を取得して記憶する
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.bo[buf].filetype == "snacks_picker_list" then
              explorer_width = vim.api.nvim_win_get_width(win)
              break
            end
          end

          picker:close()
        else
          explorer_was_open = false
        end
      end

      local function restore_explorer()
        if explorer_was_open then
          local width = explorer_width
          explorer_was_open = false
          explorer_width = nil

          vim.schedule(function()
            local opts = {
              enter = false, -- 再表示時にカーソルをファイラーに移さない
            }
            if width then
              opts.layout = {
                layout = {
                  width = width,
                },
              }
            end
            require("snacks").explorer(opts)
          end)
        end
      end

      dap.listeners.before.event_terminated["snacks_explorer_auto_hide"] = restore_explorer
      dap.listeners.before.event_exited["snacks_explorer_auto_hide"] = restore_explorer
    end,
  },
}
