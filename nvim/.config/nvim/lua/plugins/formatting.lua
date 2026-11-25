return {
  "stevearc/conform.nvim",
  opts = function(_, opts)
    opts.formatters_by_ft = opts.formatters_by_ft or {}
    opts.formatters_by_ft.cpp = { "clang-format" }
    opts.formatters_by_ft.c = { "clang-format" }
    opts.formatters_by_ft.h = { "clang-format" }
    opts.formatters_by_ft.hpp = { "clang-format" }
    opts.formatters_by_ft.rust = { "rustfmt" }
    -- Obsidianの4スペースインデントが自動整形(markdownlint-cli2 / prettier)で2スペース等に崩れるのを防ぐ
    opts.formatters_by_ft.markdown = {}
    opts.formatters_by_ft["markdown.mdx"] = {}
  end,
}
