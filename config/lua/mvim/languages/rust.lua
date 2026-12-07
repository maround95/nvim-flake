local M = {}
local Nix = require("mvim.utils.nix")

function M.setup()
  local info = require("nix-info")
  vim.lsp.config("rust-analyzer", { cmd = { "rust-analyzer" } })
  local debugging = Nix.enabled("debugging")
  vim.g.rustaceanvim = {
    dap = {
      autoload_configurations = debugging,
      adapter = debugging and {
        type = "executable",
        command = assert(info(nil, "info", "debugging", "native", "lldb")),
        name = "lldb",
      } or false,
    },
  }
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "rust") then
    return {}
  end
  return {
    {
      name = "rustaceanvim",
      dir = Nix.path("rustaceanvim"),
      lazy = false,
      build = false,
      -- Its ftplugin owns rust-analyzer; do not vim.lsp.enable it separately.
    },
    {
      name = "crates.nvim",
      dir = Nix.path("crates.nvim"),
      event = { "BufRead Cargo.toml", "BufNewFile Cargo.toml" },
      build = false,
      opts = {},
    },
    {
      "conform.nvim",
      build = false,
      opts = { formatters_by_ft = { rust = { "rustfmt" } } },
    },
  }
end

return M
