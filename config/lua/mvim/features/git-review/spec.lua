local Nix = require("mvim.utils.nix")
if not Nix.enabled("gitReview") then
  return {}
end

local nui = { name = "nui.nvim", dir = Nix.path("nui.nvim"), build = false }
local plenary = { name = "plenary.nvim", dir = Nix.path("plenary.nvim"), build = false }
local codediff = {
  name = "codediff.nvim",
  dir = Nix.path("codediff.nvim"),
  build = false,
  cmd = "CodeDiff",
  dependencies = { nui },
  opts = {
    diff = { cycle_hunks_across_files = false },
    explorer = { auto_refresh = false },
    keymaps = {
      view = {
        open_in_prev_tab = "gf",
        close_on_open_in_prev_tab = false,
      },
    },
  },
  keys = {
    { "<leader>gd", "<cmd>CodeDiff<cr>", desc = "CodeDiff review" },
    { "<leader>gh", "<cmd>CodeDiff history<cr>", desc = "CodeDiff history" },
  },
}

local diffview = {
  name = "diffview-plus.nvim",
  dir = Nix.path("diffview-plus.nvim"),
  main = "diffview",
  build = false,
  -- Native session cleanup/restore hooks must be registered before SessionLoadPost.
  lazy = false,
  dependencies = { plenary },
  opts = function()
    local actions = require("diffview.actions")
    local navigation = {
      { "n", "]f", actions.select_next_entry, { desc = "Next review file" } },
      { "n", "[f", actions.select_prev_entry, { desc = "Previous review file" } },
      { "n", "<tab>", false },
      { "n", "<s-tab>", false },
      { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close review" } },
    }
    return {
      restore_session = true,
      keymaps = {
        view = vim.deepcopy(navigation),
        file_panel = vim.deepcopy(navigation),
        file_history_panel = vim.deepcopy(navigation),
      },
    }
  end,
  keys = {
    { "<leader>gD", "<cmd>DiffviewOpen<cr>", desc = "Diffview review" },
    { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Diffview history" },
  },
}

return {
  {
    name = "neogit",
    dir = Nix.path("neogit"),
    build = false,
    cmd = "Neogit",
    dependencies = { plenary, codediff, diffview },
    opts = {
      integrations = { codediff = true, diffview = true },
      diff_viewer = "codediff",
    },
    keys = {
      { "<leader>gs", "<cmd>Neogit<cr>", desc = "Neogit" },
    },
  },
  codediff,
  diffview,
}
