local M = {}
local Nix = require("mvim.utils.nix")

function M.setup()
  vim.lsp.config("nixd", {
    settings = {
      nixd = {
        nixpkgs = { expr = "import <nixpkgs> { }" },
        formatting = { command = { "nixfmt" } },
      },
    },
  })
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "nix") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        opts.servers[#opts.servers + 1] = "nixd"
      end,
    },
    {
      name = "flake-nav-nvim",
      dir = Nix.path("flake-nav-nvim"),
      main = "flake-nav",
      lazy = false,
      build = false,
      opts = {
        diagnostics = { unused = false },
        ignore = { ".git", ".direnv", "result", "result-*", "node_modules", "tests" },
      },
    },
    {
      "conform.nvim",
      build = false,
      opts = { formatters_by_ft = { nix = { "nixfmt" } } },
    },
    {
      "none-ls.nvim",
      build = false,
      opts = function(_, opts)
        local sources = require("null-ls").builtins
        vim.list_extend(opts.sources, {
          sources.diagnostics.deadnix,
          sources.diagnostics.statix,
          sources.code_actions.statix,
        })
      end,
    },
  }
end

return M
