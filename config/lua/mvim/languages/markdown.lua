local M = {}
local Nix = require("mvim.utils.nix")

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "markdown") then
    return {}
  end
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        opts.servers[#opts.servers + 1] = "marksman"
      end,
    },
    {
      "conform.nvim",
      build = false,
      opts = {
        formatters_by_ft = {
          markdown = { "prettier", "markdown-toc" },
          ["markdown.mdx"] = { "prettier" },
        },
        formatters = {
          prettier = { options = { ft_parsers = { markdown = "markdown", ["markdown.mdx"] = "mdx" } } },
          ["markdown-toc"] = {
            condition = function(_, ctx)
              for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
                if line:match("^%s*<!%-%- toc %-%->%s*$") then return true end
              end
              return false
            end,
          },
        },
      },
    },
    {
      "none-ls.nvim",
      build = false,
      opts = function(_, opts)
        -- Upstream excludes MDX: markdownlint is a CommonMark, not MDX, parser.
        opts.sources[#opts.sources + 1] = require("null-ls").builtins.diagnostics.markdownlint
      end,
    },
  }
end

return M
