local M = {}
local Nix = require("mvim.utils.nix")

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "toml") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        opts.servers[#opts.servers + 1] = "taplo"
      end,
    },
    {
      "conform.nvim",
      build = false,
      opts = { formatters_by_ft = { toml = { lsp_format = "prefer", name = "taplo" } } },
    },
  }
end

return M
