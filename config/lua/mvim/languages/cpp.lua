local M = {}
local Nix = require("mvim.utils.nix")

function M.setup()
  vim.lsp.config("clangd", { cmd = { "clangd" }, filetypes = { "c", "cpp", "cuda" } })
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "cpp") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        opts.servers[#opts.servers + 1] = "clangd"
      end,
    },
    {
      name = "clangd_extensions.nvim",
      dir = Nix.path("clangd_extensions.nvim"),
      ft = { "c", "cpp", "cuda" },
      build = false,
      -- Upstream commands expose AST, hierarchy, memory and header actions.
    },
    {
      "conform.nvim",
      build = false,
      opts = {
        formatters_by_ft = {
          c = { "clang_format" },
          cpp = { "clang_format" },
          cuda = { "clang_format" },
        },
      },
    },
  }
end

return M
