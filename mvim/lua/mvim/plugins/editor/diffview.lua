return {
  {
    "dlyongemallo/diffview-plus.nvim",
    opts = {},
    cmd = { "DiffviewOpen", "DiffviewFileHistory" }
  },
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    keys = {
      {
        "<leader>gd",
        "<cmd>CodeDiff<cr>",
        desc = "CodeDiff",
      },
      {
        "<leader>gh",
        "<cmd>CodeDiff history<cr>",
        desc = "CodeDiff History",
      },
    },
    opts = {
      explorer = {
        auto_refresh = false,
      },
    },
  },
}
