local Nix = require("mvim.utils.nix")
if not Nix.enabled("debugging") then return {} end

local dependencies = {
  {
    name = "nvim-dap-virtual-text",
    dir = Nix.path("nvim-dap-virtual-text"),
    build = false,
    opts = {},
  },
}
if Nix.enabled("languages", "lua") then
  dependencies[#dependencies + 1] = {
    name = "one-small-step-for-vimkind",
    dir = Nix.path("one-small-step-for-vimkind"),
    build = false,
  }
end
if Nix.enabled("languages", "python") then
  dependencies[#dependencies + 1] = {
    name = "nvim-dap-python",
    dir = Nix.path("nvim-dap-python"),
    build = false,
  }
end

local specs = {
  {
    name = "nvim-dap",
    dir = Nix.path("nvim-dap"),
    build = false,
    dependencies = dependencies,
    config = function() require("mvim.features.debugging.dap").setup() end,
    keys = {
      { "<leader>db", function() require("mvim.features.debugging.dap").breakpoint() end, desc = "Toggle breakpoint" },
      { "<leader>dB", function() require("mvim.features.debugging.dap").conditional_breakpoint() end, desc = "Conditional breakpoint" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Run / continue" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>do", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dO", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to cursor" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Run last" },
      { "<leader>dP", function() require("dap").pause() end, desc = "Pause" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle debug REPL" },
    },
  },
  {
    name = "nvim-dap-view",
    dir = Nix.path("nvim-dap-view"),
    build = false,
    dependencies = { { name = "nvim-dap", dir = Nix.path("nvim-dap"), build = false } },
    opts = { auto_toggle = false },
    keys = {
      { "<leader>du", function() require("dap-view").toggle() end, desc = "Toggle debug view" },
    },
  },
}
if Nix.enabled("ui") then
  specs[#specs + 1] = {
    "lualine.nvim",
    build = false,
    opts = function(_, opts)
      local debug = require("mvim.features.debugging.dap")
      vim.list_extend(opts.sections.lualine_x, { debug.session_status, debug.breakpoint_status })
    end,
  }
end
return specs
