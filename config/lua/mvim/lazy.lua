local info = require("nix-info")
local Nix = require("mvim.utils.nix")
local specs = {
  {
    name = "lazy.nvim",
    dir = Nix.path("lazy.nvim", "start"),
    build = false,
  },
}
if Nix.enabled("icons") then
  specs[#specs + 1] = {
    name = "mini-icons",
    dir = Nix.path("mini.icons"),
    main = "mini.icons",
    lazy = true,
    build = false,
    opts = { style = "glyph" },
  }
end
vim.list_extend(specs, {
  { import = "mvim.features.ui.spec" },
  { import = "mvim.features.files.spec" },
  { import = "mvim.features.git-workspace" },
  { import = "mvim.features.buffers.spec" },
  { import = "mvim.features.code-services" },
})
if Nix.enabled("codeServices") then
  for _, language in ipairs({
    "nix", "lua", "python", "rust", "cpp", "cmake", "haskell",
    "shell", "docker", "yaml", "json", "toml", "markdown",
  }) do
    vim.list_extend(specs, require("mvim.languages." .. language).plugins())
  end
end
vim.list_extend(specs, {
  { import = "mvim.features.debugging.spec" },
  { import = "mvim.features.structure" },
  { import = "mvim.features.typing.spec" },
  { import = "mvim.features.sessions.spec" },
  { import = "mvim.features.utilities" },
  { import = "mvim.features.git-review.spec" },
})
vim.list_extend(specs, info({}, "info", "extraLazySpecs"))

require("lazy").setup({
  spec = specs,
  defaults = { lazy = true },
  install = { missing = false },
  checker = { enabled = false },
  change_detection = { enabled = false, notify = false },
  rocks = { enabled = false, hererocks = false },
  pkg = { enabled = false },
  local_spec = false,
  performance = {
    reset_packpath = false,
    rtp = { reset = false },
  },
})
