local M = {}
local Nix = require("mvim.utils.nix")

function M.setup()
  vim.lsp.config("basedpyright", {
    settings = { basedpyright = { disableOrganizeImports = true } },
  })
  vim.lsp.config("ruff", {
    on_attach = function(client)
      client.server_capabilities.hoverProvider = false
    end,
  })
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "python") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        vim.list_extend(opts.servers, { "basedpyright", "ruff" })
      end,
    },
    {
      "conform.nvim",
      build = false,
      opts = { formatters_by_ft = { python = { "ruff_format" } } },
    },
  }
end

function M.debug()
  require("dap-python").setup(assert(require("nix-info")(nil, "info", "debugging", "python")))
end

return M
