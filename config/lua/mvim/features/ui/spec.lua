local Nix = require("mvim.utils.nix")
if not Nix.enabled("ui") then return {} end

return {
  {
    name = "snacks.nvim",
    dir = Nix.path("snacks.nvim"),
    build = false,
    lazy = false,
    priority = 1000,
    opts = {
      -- Snacks renders WARN+ popups; Noice handles capture and quiet INFO feedback.
      notifier = { enabled = true, level = vim.log.levels.WARN },
      input = { enabled = true },
      -- ui.select is part of picker; other owners can extend its opts normally.
      picker = { enabled = true, ui_select = true },
      statuscolumn = { enabled = true },
    },
    config = function(_, opts)
      local notify = vim.notify
      require("snacks").setup(opts)
      -- Keep early notifications in :messages until Noice takes over at VimEnter.
      vim.notify = notify
    end,
    keys = {
      { "<leader>ut", function() require("mvim.features.ui.theme").toggle_transparency() end, desc = "Toggle transparency" },
      { "<leader>uC", function() Snacks.picker.colorschemes() end, desc = "Colorscheme" },
    },
  },
  {
    name = "noice.nvim",
    dir = Nix.path("noice.nvim"),
    build = false,
    lazy = false,
    dependencies = {
      { name = "snacks.nvim", dir = Nix.path("snacks.nvim"), build = false },
      { name = "nui.nvim", dir = Nix.path("nui.nvim"), build = false },
    },
    opts = {
      -- Noice captures editor messages and notifications in one history.
      notify = { enabled = true },
      popupmenu = { enabled = false },
      lsp = {
        progress = { enabled = false },
        hover = { enabled = false },
        signature = { enabled = false },
        message = { view = "notify" },
      },
      presets = { bottom_search = true },
      -- Defaults for messages without a more specific route below.
      messages = {
        view = "cmdline_output",
        view_error = "notify",
        view_warn = "notify",
        view_search = false,
      },
      -- Presentation: mini = bottom-right feedback, notify = Snacks popup/history,
      -- cmdline_output = upstream output split. Tune appearance/timeouts here.
      views = {
        mini = {
          timeout = 1000,
          reverse = true,
          size = { max_height = 1 }, -- Only the newest feedback line is visible.
        },
        notify = { backend = "snacks" },
      },
      -- Routing: change a route's view to change where that message appears.
      -- Keep matches narrow so command output, failures and prompts remain visible.
      routes = {
        {
          filter = { event = "notify", kind = "info" },
          view = "mini",
        },
        -- Gitsigns navigation uses nvim_echo: "Hunk 1 of 2".
        {
          filter = { event = "msg_show", kind = "", find = "^Hunk %d+ of %d+$" },
          view = "mini",
        },
        -- Saves go to Snacks history, below its WARN popup threshold.
        {
          filter = { event = "msg_show", kind = "", find = " written$" },
          view = "notify",
        },
        -- Explicit shell output, including failures, needs room rather than a toast.
        {
          filter = { event = "msg_show", kind = { "shell_out", "shell_err" } },
          view = "cmdline_output",
        },
      },
    },
    keys = {
      { "<leader>un", "<cmd>Noice history<cr>", desc = "Message history" },
    },
  },
  {
    name = "lualine.nvim",
    dir = Nix.path("lualine.nvim"),
    build = false,
    event = "VimEnter",
    opts = function(_, opts)
      return vim.tbl_deep_extend("keep", opts, require("mvim.features.ui.status").opts())
    end,
    config = function(_, opts)
      require("mvim.features.ui.status").setup()
      require("lualine").setup(opts)
    end,
  },
  {
    name = "which-key.nvim",
    dir = Nix.path("which-key.nvim"),
    build = false,
    event = "VeryLazy",
    opts = {
      icons = { mappings = false },
      spec = {
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>h", group = "hunks" },
        { "<leader>b", group = "buffers" },
        { "<leader>w", group = "windows" },
        { "<leader><Tab>", group = "tabs" },
        { "<leader>s", group = "sessions" },
        { "<leader>c", group = "code" },
        { "<leader>d", group = "debug" },
        { "<leader>x", group = "diagnostics / lists" },
        { "<leader>u", group = "toggles" },
        { "gs", group = "surround" },
      },
    },
    keys = {
      { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer keymaps" },
      { "<C-w><Space>", function() require("which-key").show({ keys = "<C-w>", loop = true }) end,
        desc = "Window actions" },
    },
  },
}
