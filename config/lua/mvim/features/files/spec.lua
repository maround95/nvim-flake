local Nix = require("mvim.utils.nix")
if not Nix.enabled("files") then return {} end
local function workflow(name)
  return function() require("mvim.features.files.search")[name]() end
end
local function picker(name)
  return function() Snacks.picker[name]() end
end
local function todo(keywords)
  return function()
    require("todo-comments")
    Snacks.picker.todo_comments({ cwd = require("mvim.utils.root").get(), keywords = keywords })
  end
end

local todo_keys = {}
if Nix.enabled("utilities") then
  todo_keys = {
    { "<leader>ft", todo(), desc = "TODO comments" },
    { "<leader>fT", todo({ "TODO", "FIX", "FIXME" }), desc = "TODO / FIX / FIXME" },
  }
end

return {
  {
    name = "snacks.nvim", dir = Nix.path("snacks.nvim"), build = false,
    lazy = false,
    opts = require("mvim.features.files.search").opts,
    keys = vim.list_extend({
      { "<leader>ff", workflow("files"), desc = "Worktree files" },
      { "<leader>fF", workflow("cwd_files"), desc = "Cwd files (all)" },
      { "<leader>fg", workflow("grep"), desc = "Worktree grep" },
      { "<leader>fG", workflow("cwd_grep"), desc = "Cwd grep" },
      { "<leader>fw", workflow("word"), mode = { "n", "x" }, desc = "Worktree word / selection" },
      { "<leader>fW", workflow("cwd_word"), mode = { "n", "x" }, desc = "Cwd word / selection" },
      { "<leader>fl", picker("lines"), desc = "Buffer lines" },
      { "<leader>fb", picker("buffers"), desc = "Buffers" },
      { "<leader>fr", picker("recent"), desc = "Recent files" },
      { "<leader>fs", picker("lsp_symbols"), desc = "Document symbols" },
      { "<leader>fS", picker("lsp_workspace_symbols"), desc = "Workspace symbols" },
      { "<leader>fk", picker("keymaps"), desc = "Keymaps" },
      { "<leader>fh", picker("help"), desc = "Help" },
      { "<leader>fd", picker("diagnostics_buffer"), desc = "Buffer diagnostics" },
      { "<leader>fD", picker("diagnostics"), desc = "Workspace diagnostics" },
      { "<leader><Space>", workflow("files"), desc = "Worktree files" },
      { "<leader>/", workflow("grep"), desc = "Worktree grep" },
      { "<leader>,", picker("buffers"), desc = "Buffers" },
    }, todo_keys),
  },
  {
    name = "yazi.nvim", dir = Nix.path("yazi.nvim"), build = false,
    dependencies = {
      { name = "plenary.nvim", dir = Nix.path("plenary.nvim"), build = false },
    },
    cmd = "Yazi",
    keys = {
      { "<leader>e", function() require("yazi").toggle() end, desc = "Toggle files (resume)" },
      { "<leader>E", function() require("yazi").yazi(nil, vim.fn.getcwd(), { new_tab = true }) end, desc = "Files at cwd (new tab)" },
      { "<leader>fe", function() require("yazi").yazi(nil, nil, { new_tab = true }) end, desc = "Reveal current file (new Yazi tab)" },
    },
    opts = {
      integrations = { grep_in_directory = "snacks.picker", grep_in_selected_files = "snacks.picker" },
      keymaps = { replace_in_directory = false },
      future_features = {
        yazi_plugin_keymaps = {
          mvim_open = "<Enter>",
          mvim_open_selected = "o",
          mvim_hide = "q",
        },
      },
    },
    config = function(_, opts) require("mvim.features.files.yazi").setup(opts) end,
  },
}
