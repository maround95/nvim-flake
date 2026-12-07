local Nix = require("mvim.utils.nix")
if not Nix.enabled("buffers") then return {} end

return {
  {
    name = "snacks.nvim",
    dir = Nix.path("snacks.nvim"),
    build = false,
    lazy = false,
    opts = {},
  },
  {
    name = "harpoon2",
    dir = Nix.path("harpoon2"),
    main = "harpoon",
    build = false,
    lazy = false,
    dependencies = {
      { name = "plenary.nvim", dir = Nix.path("plenary.nvim"), build = false },
    },
    opts = function() return require("mvim.features.buffers.pins").opts() end,
    config = function(_, opts)
      require("mvim.features.buffers.pins").setup()
      require("harpoon"):setup(opts)
    end,
  },
  {
    name = "nvim-cokeline",
    dir = Nix.path("nvim-cokeline"),
    main = "cokeline",
    build = false,
    lazy = false,
    dependencies = {
      { name = "harpoon2", dir = Nix.path("harpoon2"), build = false },
    },
    opts = function() return require("mvim.features.buffers.buffers").opts() end,
    config = function(_, opts)
      require("cokeline").setup(opts)
      require("mvim.features.buffers.buffers").setup()
    end,
  },
}
