local M = {}
local Nix = require("mvim.utils.nix")

function M.setup()
  vim.lsp.config("neocmake", {
    cmd = { "neocmakelsp", "stdio" },
    -- cmake-lint below is the sole CMake lint provider.
    init_options = { lint = { enable = false } },
  })
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "cmake") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        opts.servers[#opts.servers + 1] = "neocmake"
      end,
    },
    {
      name = "cmake-tools.nvim",
      dir = Nix.path("cmake-tools.nvim"),
      build = false,
      cmd = {
        "CMakeGenerate", "CMakeBuild", "CMakeClean", "CMakeRun",
        "CMakeSelectConfigurePreset", "CMakeSelectBuildPreset",
        "CMakeSelectBuildTarget", "CMakeSelectLaunchTarget",
      },
      dependencies = {
        {
          name = "plenary.nvim",
          dir = Nix.path("plenary.nvim"),
          build = false,
        },
      },
      opts = {
        cmake_regenerate_on_save = false,
        cmake_virtual_text_support = false,
        cmake_compile_commands_options = { action = "none" },
        cmake_notifications = { runner = { enabled = false }, executor = { enabled = false } },
      },
    },
    {
      "conform.nvim",
      build = false,
      opts = { formatters_by_ft = { cmake = { "cmake_format" } } },
    },
    {
      "none-ls.nvim",
      build = false,
      opts = function(_, opts)
        opts.sources[#opts.sources + 1] = require("null-ls").builtins.diagnostics.cmake_lint
      end,
    },
  }
end

return M
