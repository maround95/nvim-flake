local Nix = require("mvim.utils.nix")
if not Nix.enabled("codeServices") then
  return {}
end

return {
  {
    name = "snacks.nvim",
    dir = Nix.path("snacks.nvim"),
    lazy = false,
    build = false,
    opts = { picker = { enabled = true } },
  },
  {
    name = "nvim-lspconfig",
    dir = Nix.path("nvim-lspconfig"),
    lazy = false,
    build = false,
    -- Language modules append names here; establish defaults in early setup.
    opts = { servers = {} },
    config = function(_, opts)
      vim.lsp.enable(opts.servers)
    end,
  },
  {
    name = "conform.nvim",
    dir = Nix.path("conform.nvim"),
    build = false,
    cmd = "ConformInfo",
    opts = {
      default_format_opts = { lsp_format = "never" },
      -- Use the Nix tool, not a project-local node_modules executable.
      formatters = { prettier = { command = "prettier" } },
    },
    keys = {
      {
        "<leader>cf",
        function()
          local conform = require("conform")
          local formatters, lsp = conform.list_formatters_to_run(0)
          if #formatters == 0 and not lsp then
            vim.notify("No formatter available; see :ConformInfo", vim.log.levels.WARN)
            return
          end
          conform.format({ async = true })
        end,
        mode = { "n", "x" },
        desc = "Format buffer or selection",
      },
    },
  },
  {
    name = "none-ls.nvim",
    dir = Nix.path("none-ls.nvim"),
    main = "null-ls",
    event = { "BufReadPost", "BufNewFile" },
    build = false,
    dependencies = {
      {
        name = "plenary.nvim",
        dir = Nix.path("plenary.nvim"),
        build = false,
      },
    },
    opts = { sources = {} },
  },
  {
    name = "trouble.nvim",
    dir = Nix.path("trouble.nvim"),
    build = false,
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Workspace diagnostics" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics" },
      { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix (Trouble)" },
      { "<leader>xL", "<cmd>Trouble loclist toggle<cr>", desc = "Location list (Trouble)" },
    },
  },
}
