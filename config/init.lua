vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.o.exrc = true

require("mvim.features.ui.theme")
require("mvim.core.options")
require("mvim.core.keymaps")
require("mvim.core.autocmds")
require("mvim.features.files.navigation").setup()
require("mvim.lsp").setup()
require("mvim.lazy")
require("mvim.features.typing.typing").setup()
