local M = {}
local Nix = require("mvim.utils.nix")

function M.setup()
  local filetypes = { "yaml", "yaml.gitlab", "yaml.helm-values" }
  if not Nix.enabled("languages", "docker") then
    filetypes[#filetypes + 1] = "yaml.docker-compose"
  end
  vim.lsp.config("yamlls", {
    cmd = { "yaml-language-server", "--stdio" },
    -- Compose has its own server when enabled.
    filetypes = filetypes,
    root_dir = function(buf, on_dir)
      -- helm-ls.nvim also labels values.yaml outside charts as Helm values.
      if vim.bo[buf].filetype == "yaml.helm-values" and vim.fs.root(buf, "Chart.yaml") then
        return
      end
      on_dir(vim.fs.root(buf, ".git") or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)) or vim.fn.getcwd())
    end,
    settings = {
      redhat = { telemetry = { enabled = false } },
      yaml = {
        schemaStore = { enable = false, url = "" },
        schemas = require("schemastore").yaml.schemas(),
        validate = true,
        format = { enable = false },
      },
    },
  })
  vim.lsp.config("helm_ls", {
    workspace_required = true,
    settings = {
      ["helm-ls"] = {
        yamlls = {
          enabled = true,
          path = "yaml-language-server",
          config = { validate = true, format = { enable = false } },
        },
      },
    },
  })
end

function M.plugins()
  if not Nix.enabled("codeServices") or not Nix.enabled("languages", "yaml") then
    return {}
  end
  local formatters = {
    yaml = { "prettier" },
    ["yaml.gitlab"] = { "prettier" },
    ["yaml.helm-values"] = { "prettier" },
  }
  local parsers = {
    yaml = "yaml",
    ["yaml.gitlab"] = "yaml",
    ["yaml.helm-values"] = "yaml",
  }
  if not Nix.enabled("languages", "docker") then
    formatters["yaml.docker-compose"] = { "prettier" }
    parsers["yaml.docker-compose"] = "yaml"
  end
  -- No generic YAML formatter for Helm templates: it would rewrite Go syntax.
  return {
    {
      "nvim-lspconfig",
      build = false,
      opts = function(_, opts)
        vim.list_extend(opts.servers, { "yamlls", "helm_ls" })
      end,
    },
    {
      "conform.nvim",
      build = false,
      opts = {
        formatters_by_ft = formatters,
        formatters = { prettier = { options = { ft_parsers = parsers } } },
      },
    },
    {
      name = "SchemaStore.nvim",
      dir = Nix.path("SchemaStore.nvim", "start"),
      lazy = false,
      build = false,
    },
    {
      name = "helm-ls.nvim",
      dir = Nix.path("helm-ls.nvim"),
      main = "helm-ls",
      lazy = false,
      build = false,
      opts = {
        conceal_templates = { enabled = false },
        indent_hints = { enabled = false },
        action_highlight = { enabled = false },
      },
    },
  }
end

return M
