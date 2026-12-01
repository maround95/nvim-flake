return {

  -- add json to treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "java", "kotlin" } },
  },

  {
    "AlexandrosAlexiou/intellij-server",
    enabled = false,
    ft = { "java", "kotlin" },
    dependencies = { "mfussenegger/nvim-dap" }, -- optional
    build = ":IntellijServerInstall",           -- auto-download on install/update
    opts = {
      server_path = "FILL_THIS_LATER",
      jvm_args = { "-Xmx16g" },

    },
    -- config = function(opts)
    --   require("intellij-server").setup(opts)
    -- end,
  }

}
