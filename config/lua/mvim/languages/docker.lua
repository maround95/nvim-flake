local M = {}
local Nix = require("mvim.utils.nix")

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "docker") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        vim.list_extend(opts.servers, { "dockerls", "docker_compose_language_service" })
      end,
    },
    {
      "conform.nvim",
      build = false,
      opts = {
        formatters_by_ft = {
          dockerfile = { lsp_format = "prefer", name = "dockerls" },
          ["yaml.docker-compose"] = { "prettier" },
        },
        formatters = {
          prettier = { options = { ft_parsers = { ["yaml.docker-compose"] = "yaml" } } },
        },
      },
    },
    {
      "none-ls.nvim",
      build = false,
      opts = function(_, opts)
        opts.sources[#opts.sources + 1] = require("null-ls").builtins.diagnostics.hadolint
      end,
    },
  }
end

return M
