local M = {}
local Nix = require("mvim.utils.nix")

function M.setup()
  vim.lsp.config("jsonls", {
    cmd = { "vscode-json-language-server", "--stdio" },
    -- JSON LS does not parse JSON5; do not attach it and report false errors.
    filetypes = { "json", "jsonc" },
    init_options = { provideFormatter = false },
    settings = {
      json = {
        schemas = require("schemastore").json.schemas(),
        validate = { enable = true },
      },
    },
  })
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "json") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        opts.servers[#opts.servers + 1] = "jsonls"
      end,
    },
    {
      "conform.nvim",
      build = false,
      opts = {
        formatters_by_ft = {
          json = { "prettier" },
          jsonc = { "prettier" },
          json5 = { "prettier" },
        },
        formatters = {
          prettier = { options = { ft_parsers = { json = "json", jsonc = "json", json5 = "json5" } } },
        },
      },
    },
    {
      name = "SchemaStore.nvim",
      dir = Nix.path("SchemaStore.nvim", "start"),
      lazy = false,
      build = false,
    },
  }
end

return M
