local M = {}
local Nix = require("mvim.utils.nix")
local project_configs = { ".emmyrc.json", ".emmyrc.lua", ".luarc.json", ".luarc.jsonc" }

local function has_project_config(root)
  return #vim.fs.find(project_configs, { path = root, upward = true, type = "file" }) > 0
end

function M.setup()
  -- EmmyLua accepts "Lua", which lazydev supplies with LuaJIT/Neovim types.
  -- A non-null "emmylua" namespace would shadow it. Do this before native
  -- exrc, so project Lua may deliberately select either namespace instead.
  vim.lsp.config("emmylua_ls", { settings = { emmylua = vim.NIL } })
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "lua") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        opts.servers[#opts.servers + 1] = "emmylua_ls"
      end,
    },
    {
      name = "lazydev.nvim",
      dir = Nix.path("lazydev.nvim"),
      lazy = false,
      build = false,
      opts = {
        integrations = { cmp = false },
        enabled = function(root)
          return vim.g.lazydev_enabled ~= false and not has_project_config(root)
        end,
      },
    },
    {
      "conform.nvim",
      build = false,
      opts = { formatters_by_ft = { lua = { "stylua" } } },
    },
  }
end

function M.debug()
  local dap = require("dap")
  dap.adapters.nlua = function(callback, config)
    callback({ type = "server", host = config.host or "127.0.0.1", port = config.port or 8086 })
  end
  dap.configurations.lua = dap.configurations.lua or {}
  table.insert(dap.configurations.lua, {
    type = "nlua",
    request = "attach",
    name = "Attach to Neovim (OSV)",
  })
end

return M
