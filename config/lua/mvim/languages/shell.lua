local M = {}
local Nix = require("mvim.utils.nix")

function M.setup()
  vim.lsp.config("bashls", {
    settings = { bashIde = { shellcheckPath = "shellcheck", shfmt = { path = "" } } },
  })
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "shell") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        opts.servers[#opts.servers + 1] = "bashls"
      end,
    },
    {
      "conform.nvim",
      build = false,
      opts = { formatters_by_ft = { sh = { "shfmt" }, bash = { "shfmt" } } },
    },
  }
end

return M
