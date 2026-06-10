return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      cpp = { "clang-format" },
      c = { "clang-format" },
      h = { "clang-format" },
      hpp = { "clang-format" },
      rust = { "rustfmt" },
    },
  },
}
