local M = {}
local Nix = require("mvim.utils.nix")

function M.setup()
  -- haskell-tools owns HLS; its ftplugins read this after native project Lua.
  vim.g.haskell_tools = {
    hls = {
      default_settings = {
        haskell = { plugin = { ["ghcide-completions"] = { config = { snippetsOn = false } } } },
      },
    },
    tools = { hoogle = { mode = "browser" }, tags = { enable = false } },
    dap = { auto_discover = false },
  }
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "haskell") then
    return {}
  end
  return {
    {
      name = "haskell-tools.nvim",
      dir = Nix.path("haskell-tools.nvim"),
      lazy = false,
      build = false,
      -- :Haskell provides Hoogle/REPL; HLS code actions/lenses provide evaluation.
    },
    {
      "conform.nvim",
      build = false,
      opts = {
        formatters_by_ft = {
          haskell = { "fourmolu" },
          lhaskell = { "fourmolu" },
          cabal = { "cabal_fmt" },
        },
      },
    },
  }
end

return M
