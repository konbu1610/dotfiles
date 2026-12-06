return {
  -- lua/plugins/lsp.lua で nvim-lspconfig の config を上書きしているため、
  -- Mason で jdtls / java-debug-adapter を確実に導入させる
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      for _, pkg in ipairs({ "jdtls", "java-debug-adapter" }) do
        if not vim.tbl_contains(opts.ensure_installed, pkg) then
          table.insert(opts.ensure_installed, pkg)
        end
      end
    end,
  },

  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      local java_acl_jar = vim.env.JAVA_ACL_JAR or vim.fn.expand("$HOME/Documents/code/ac-library-java/ac_library.jar")
      local referenced_libraries = {}
      if vim.fn.filereadable(java_acl_jar) == 1 then
        table.insert(referenced_libraries, java_acl_jar)
      end

      -- Homebrew の OpenJDK 25 を確実に使用する
      local java_bin = "/opt/homebrew/opt/openjdk@25/bin/java"
      if vim.fn.executable(java_bin) == 1 then
        opts.cmd = opts.cmd or { vim.fn.exepath("jdtls") }
        table.insert(opts.cmd, "--java-executable")
        table.insert(opts.cmd, java_bin)
      end

      -- Maven/Gradle プロジェクト以外（競プロの単一 Main.java フォルダ）では、
      -- 親の .git ではなく問題ディレクトリ単位をルートにして Main クラスの衝突を防ぐ
      opts.root_dir = function(path)
        local build_root = vim.fs.root(path, {
          "pom.xml",
          "build.gradle",
          "build.gradle.kts",
          "settings.gradle",
          "settings.gradle.kts",
          "mvnw",
          "gradlew",
        })
        if build_root then
          return build_root
        end
        return vim.fs.dirname(path)
      end

      -- 同名ディレクトリ（例: abc473/a と abc474/a）で jdtls のワークスペースが衝突しないようにする
      opts.project_name = function(root_dir)
        if not root_dir then
          return nil
        end
        return vim.fs.basename(root_dir) .. "-" .. vim.fn.sha256(root_dir):sub(1, 12)
      end

      -- WezTerm ペイン切替 (<leader>t) と衝突する JUnit 用キーマップを無効化
      opts.test = false

      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          project = {
            referencedLibraries = referenced_libraries,
          },
          completion = {
            favoriteStaticMembers = {
              "java.lang.Math.*",
              "java.util.Arrays.*",
              "java.util.Collections.*",
            },
          },
          sources = {
            organizeImports = {
              starThreshold = 9999,
              staticStarThreshold = 9999,
            },
          },
        },
      })

      return opts
    end,
  },
}
