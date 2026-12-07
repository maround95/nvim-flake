local Nix = require("mvim.utils.nix")
if not Nix.enabled("sessions") then return {} end

local specs = {
  {
    name = "mini.sessions",
    dir = Nix.path("mini.sessions"),
    build = false,
    lazy = false,
    opts = {
      directory = vim.fn.stdpath("state") .. "/sessions/" .. vim.fn.sha256(vim.fn.getcwd()),
      file = "",
      autoread = false,
      autowrite = true,
      force = { read = false, write = false, delete = false },
      verbose = { read = false, write = false, delete = false },
    },
    config = function(_, opts)
      require("mini.sessions").setup(opts)
      require("mvim.features.sessions.sessions").setup()
    end,
    keys = {
      { "<leader>ss", function() require("mvim.features.sessions.sessions").save() end, desc = "Save active session" },
      { "<leader>sS", function() require("mvim.features.sessions.sessions").save_as() end, desc = "Create / save session as" },
      { "<leader>sl", function() require("mvim.features.sessions.sessions").restore() end, desc = "Restore session" },
      { "<leader>sL", function() require("mvim.features.sessions.sessions").latest() end, desc = "Restore latest session" },
      { "<leader>sd", function() require("mvim.features.sessions.sessions").delete() end, desc = "Delete session" },
      { "<leader>st", function() require("mvim.features.sessions.sessions").stop() end, desc = "Stop session updates" },
    },
  },
}

if Nix.enabled("ui") then
  specs[#specs + 1] = {
    name = "snacks.nvim",
    dir = Nix.path("snacks.nvim"),
    build = false,
    opts = {
      dashboard = {
        enabled = true,
        preset = {
          keys = {
            { key = "e", desc = "Files (cwd)", enabled = Nix.enabled("files"),
              action = function() require("yazi").yazi(nil, vim.fn.getcwd()) end },
            { key = "n", desc = "New file", action = ":ene" },
            { key = "s", desc = "Restore session", action = function() require("mvim.features.sessions.sessions").restore() end },
            { key = "l", desc = "Restore latest session", action = function() require("mvim.features.sessions.sessions").latest() end },
            { key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = { { section = "keys", gap = 1 } },
      },
    },
  }
end

return specs
