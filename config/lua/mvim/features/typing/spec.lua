local Nix = require("mvim.utils.nix")
if not Nix.enabled("typing") then return {} end

local function plain_items(_, items)
  return vim.tbl_filter(function(item)
    return item.insertTextFormat ~= vim.lsp.protocol.InsertTextFormat.Snippet
      and item.kind ~= vim.lsp.protocol.CompletionItemKind.Snippet
  end, items)
end

local function cmdline_next(cmp)
  return cmp.select_next() or cmp.show({ initial_selected_item_idx = 1 })
end

local function cmdline_prev(cmp)
  return cmp.select_prev() or cmp.show({ initial_selected_item_idx = -1 })
end

return {
  {
    name = "blink.cmp",
    dir = Nix.path("blink.cmp"),
    build = false,
    lazy = false,
    dependencies = {
      {
        name = "colorful-menu.nvim",
        dir = Nix.path("colorful-menu.nvim"),
        build = false,
        opts = { max_width = 44 },
      },
    },
    opts = {
      fuzzy = { implementation = "rust", prebuilt_binaries = { download = false } },
      keymap = {
        preset = "none",
        ["<C-j>"] = { "select_next" },
        ["<C-k>"] = { "select_prev" },
        ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
        ["<C-p>"] = { "show_signature", "hide_signature" },
        ["<C-e>"] = { "hide" },
      },
      completion = {
        list = { selection = { preselect = false, auto_insert = false } },
        accept = { auto_brackets = { enabled = false } },
        ghost_text = { enabled = false },
        documentation = { auto_show = false },
        menu = {
          max_height = 6,
          draw = {
            columns = { { "kind_icon" }, { "label" } },
            components = {
              label = {
                width = { max = 44 },
                text = function(ctx) return require("colorful-menu").blink_components_text(ctx) end,
                highlight = function(ctx) return require("colorful-menu").blink_components_highlight(ctx) end,
              },
            },
          },
        },
      },
      signature = { enabled = true, trigger = { enabled = false } },
      sources = {
        default = { "lsp", "path", "buffer" },
        providers = {
          lsp = { score_offset = 4, transform_items = plain_items },
        },
      },
      cmdline = {
        keymap = {
          preset = "none",
          ["<Tab>"] = { cmdline_next },
          ["<S-Tab>"] = { cmdline_prev },
          ["<C-j>"] = { cmdline_next },
          ["<C-k>"] = { cmdline_prev },
          ["<C-Space>"] = { "show" },
          ["<CR>"] = { "accept", "fallback" },
          ["<C-e>"] = { "hide" },
        },
        sources = function()
          if vim.fn.getcmdtype() == ":" then return { "cmdline" } end
          return { "buffer" }
        end,
        completion = {
          list = { selection = { preselect = false, auto_insert = false } },
          ghost_text = { enabled = false },
          menu = { auto_show = function() return vim.fn.getcmdtype() == ":" end },
        },
      },
    },
  },
  {
    name = "mini.keymap",
    dir = Nix.path("mini.keymap"),
    build = false,
    lazy = false,
    dependencies = {
      {
        name = "nvim-autopairs",
        dir = Nix.path("nvim-autopairs"),
        build = false,
        opts = { map_cr = false, map_bs = false },
      },
    },
    opts = {},
    config = function(_, opts)
      require("mini.keymap").setup(opts)
      require("mvim.features.typing.typing").setup_keymaps()
    end,
  },
}
