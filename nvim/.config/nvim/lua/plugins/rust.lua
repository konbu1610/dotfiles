return {
  {
    "mrcjkb/rustaceanvim",
    opts = function(_, opts)
      -- デフォルトは Mason でインストールされる CodeLLDB を使用します（推奨）。
      -- Homebrew でインストールした LLVM の lldb-dap を使用したい場合は、
      -- 以下のコメントアウトを解除してください。
      --[[
      opts.dap = {
        adapter = {
          type = "executable",
          command = "/opt/homebrew/opt/llvm/bin/lldb-dap",
          name = "rt_lldb",
        },
      }
      --]]
      return opts
    end,
    config = function(_, opts)
      -- カスタム dap.adapter が設定されていない場合のみ Mason の codelldb をセットアップする
      if not (opts.dap and opts.dap.adapter) and LazyVim.has("mason.nvim") then
        local codelldb = vim.fn.exepath("codelldb")
        local codelldb_lib_ext = io.popen("uname"):read("*l") == "Linux" and ".so" or ".dylib"
        local library_path = vim.fn.expand("$MASON/opt/lldb/lib/liblldb" .. codelldb_lib_ext)
        opts.dap = {
          adapter = require("rustaceanvim.config").get_codelldb_adapter(codelldb, library_path),
        }
      end
      vim.g.rustaceanvim = vim.tbl_deep_extend("keep", vim.g.rustaceanvim or {}, opts or {})
      if vim.fn.executable("rust-analyzer") == 0 then
        LazyVim.error(
          "**rust-analyzer** not found in PATH, please install it.\nhttps://rust-analyzer.github.io/",
          { title = "rustaceanvim" }
        )
      end
    end,
  },
}
