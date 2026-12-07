local Nix = require("mvim.utils.nix")
if not Nix.enabled("utilities") then return {} end

local specs = {
  {
    name = "atone.nvim",
    dir = Nix.path("atone.nvim"),
    build = false,
    cmd = "Atone",
    opts = { marks = { persist = false, finders = { "builtin" } } },
    keys = {
      { "<leader>uu", "<cmd>Atone toggle<cr>", desc = "Undo tree (Enter applies, q closes)" },
    },
  },
  {
    name = "todo-comments.nvim",
    dir = Nix.path("todo-comments.nvim"),
    build = false,
    event = { "BufReadPost", "BufNewFile" },
    dependencies = {
      { name = "plenary.nvim", dir = Nix.path("plenary.nvim"), build = false },
    },
    opts = { signs = false },
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Next TODO" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous TODO" },
    },
  },
  {
    name = "render-markdown.nvim",
    dir = Nix.path("render-markdown.nvim"),
    build = false,
    ft = "markdown",
    cmd = "RenderMarkdown",
    opts = {
      render_modes = { "n" },
      heading = { sign = false, icons = {}, width = "block" },
      code = { sign = false, width = "block", right_pad = 1 },
      sign = { enabled = false },
      latex = { enabled = false },
      anti_conceal = { above = 1, below = 1 },
    },
    keys = {
      { "<leader>um", function() require("render-markdown").toggle() end, desc = "Toggle Markdown rendering" },
    },
  },
  {
    name = "live-preview.nvim",
    dir = Nix.path("live-preview.nvim"),
    build = false,
    cmd = "LivePreview",
    opts = { address = "127.0.0.1" },
    config = function(_, opts) require("livepreview.config").set(opts) end,
    keys = {
      { "<leader>cp", "<cmd>LivePreview start<cr>", desc = "Open browser preview" },
      { "<leader>cP", "<cmd>LivePreview close<cr>", desc = "Stop preview server" },
    },
  },
}

if Nix.enabled("ui") then
  specs[#specs + 1] = {
    name = "snacks.nvim",
    dir = Nix.path("snacks.nvim"),
    build = false,
    keys = {
      { "<leader>.", function() Snacks.scratch() end, desc = "Toggle scratch" },
      { "<leader>S", function() Snacks.scratch.select() end, desc = "Select scratch" },
      { "<leader>wz", function() Snacks.zen.zoom() end, desc = "Zoom window" },
    },
  }
end

return specs
