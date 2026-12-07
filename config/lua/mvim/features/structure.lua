local Nix = require("mvim.utils.nix")
if not Nix.enabled("structure") then return {} end

return {
  {
    name = "nvim-treesitter",
    dir = Nix.path("nvim-treesitter"),
    build = false,
    lazy = false,
    -- Only explicit :TSInstall/:TSUpdate writes here; upstream prepends it.
    opts = { install_dir = vim.fn.stdpath("data") .. "/site" },
    config = function(_, opts)
      require("nvim-treesitter").setup(opts)
      local group = vim.api.nvim_create_augroup("mvim.structure", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        callback = function(event)
          local parser = vim.treesitter.get_parser(event.buf, nil, { error = false })
          if not parser then return end
          if not vim.b[event.buf].mvim_ts_disabled then vim.treesitter.start(event.buf) end
          if vim.treesitter.query.get(parser:lang(), "indents") then
            vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
          if vim.treesitter.query.get(parser:lang(), "folds") then
            vim.wo[0][0].foldmethod = "expr"
            vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          end
        end,
      })
      vim.keymap.set("n", "<leader>uT", function()
        if not vim.treesitter.get_parser(0, nil, { error = false }) then return end
        vim.b.mvim_ts_disabled = not vim.b.mvim_ts_disabled
        if vim.b.mvim_ts_disabled then
          vim.treesitter.stop()
        else
          vim.treesitter.start()
        end
      end, { desc = "Toggle Tree-sitter highlighting" })
    end,
  },
  {
    name = "nvim-treesitter-textobjects",
    dir = Nix.path("nvim-treesitter-textobjects"),
    build = false,
    lazy = false,
    opts = { move = { set_jumps = true } },
    config = function(_, opts)
      require("nvim-treesitter-textobjects").setup(opts)
      local move = require("nvim-treesitter-textobjects.move")
      for key, action in pairs({
        ["]m"] = { "goto_next_start", "@function.outer", "Next definition start" },
        ["[m"] = { "goto_previous_start", "@function.outer", "Previous definition start" },
        ["]M"] = { "goto_next_end", "@function.outer", "Next definition end" },
        ["[M"] = { "goto_previous_end", "@function.outer", "Previous definition end" },
        ["],"] = { "goto_next_start", "@parameter.outer", "Next parameter start" },
        ["[,"] = { "goto_previous_start", "@parameter.outer", "Previous parameter start" },
      }) do
        vim.keymap.set({ "n", "x", "o" }, key, function()
          move[action[1]](action[2], "textobjects")
        end, { desc = action[3] })
      end
    end,
  },
  {
    name = "mini-ai",
    dir = Nix.path("mini.ai"),
    main = "mini.ai",
    build = false,
    lazy = false,
    opts = function()
      local gen = require("mini.ai").gen_spec
      return {
        custom_textobjects = {
          m = gen.treesitter({ a = "@function.outer", i = "@function.inner" }),
          c = gen.treesitter({ a = "@class.outer", i = "@class.inner" }),
          o = gen.treesitter({
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
          t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" },
          d = { "%f[%d]%d+" },
          e = {
            { "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
            "^().*()$",
          },
          u = gen.function_call(),
          U = gen.function_call({ name_pattern = "[%w_]" }),
        },
      }
    end,
  },
  {
    name = "mini-surround",
    dir = Nix.path("mini.surround"),
    main = "mini.surround",
    build = false,
    lazy = false,
    opts = {
      mappings = { add = "gsa", delete = "gsd", replace = "gsr", find = "gsf", find_left = "gsF", highlight = "gsh" },
    },
  },
  {
    name = "ts-comments.nvim",
    dir = Nix.path("ts-comments.nvim"),
    build = false,
    lazy = false,
    -- Setup precedes the first FileType and commentstring lookup, including Nix.
    opts = { lang = { nix = "# %s" } },
  },
  {
    name = "nvim-ts-autotag",
    dir = Nix.path("nvim-ts-autotag"),
    build = false,
    lazy = false,
    opts = {},
  },
}
