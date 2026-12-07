local M = {}
local background = vim.env.MVIM_BACKGROUND
if background and background ~= "" then
  assert(background == "light" or background == "dark", "MVIM_BACKGROUND must be light or dark")
  vim.o.background = background
end

local transparent = vim.env.MVIM_TRANSPARENT
assert(not transparent or transparent == "" or transparent == "0" or transparent == "1",
  "MVIM_TRANSPARENT must be 0 or 1")
local is_transparent = transparent == "1"
require("nightfox").setup({ options = { transparent = false } })

local function refresh()
  if is_transparent then
    for _, group in ipairs({ "Normal", "NormalNC", "NormalFloat", "SignColumn", "EndOfBuffer" }) do
      local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
      hl.bg = nil
      vim.api.nvim_set_hl(0, group, hl)
    end
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("mvim_theme", { clear = true }),
  callback = refresh,
})

function M.toggle_transparency()
  is_transparent = not is_transparent
  vim.cmd.colorscheme(vim.g.colors_name or "habamax")
end

local scheme = vim.env.MVIM_COLORSCHEME
if scheme and scheme ~= "" then
  local ok, err = pcall(vim.cmd.colorscheme, scheme)
  if not ok then
    vim.cmd.colorscheme("habamax")
    vim.schedule(function()
      vim.notify("Colorscheme failed: " .. err, vim.log.levels.ERROR)
    end)
  end
end
refresh()

return M
