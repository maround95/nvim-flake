local M = {}

local function closer_width()
  local pos = vim.api.nvim_win_get_cursor(0)
  local row, col = pos[1] - 1, pos[2]
  local suffix = vim.api.nvim_get_current_line():sub(col + 1)
  local char = suffix:sub(1, 1)
  if char == ")" or char == "]" or char == "}" then return 1 end

  local width = 1
  local fence = vim.bo.filetype == "markdown"
    and (suffix:match("^(```+)") or suffix:match("^(~~~+)"))
  if fence then
    width = #fence
  elseif vim.bo.filetype == "nix" and char == "'" then
    if suffix:sub(1, 2) ~= "''" then return 0 end
    width = 2
  elseif char ~= '"' and char ~= "'" and char ~= "`" then
    return 0
  end

  -- No parser, incomplete syntax, or an opening quote: leave Tab native.
  local ok, node = pcall(vim.treesitter.get_node, {
    pos = { row, col },
    ignore_injections = false,
  })
  if not ok or not node then return 0 end
  if fence then
    local parent = node:parent()
    local sr, sc, er, ec = node:range()
    if node:type() == "fenced_code_block_delimiter"
      and parent and parent:type() == "fenced_code_block"
      and not parent:has_error()
      and node:prev_named_sibling() and sr == row and sc == col
      and er == row and ec == col + width then
      return width
    end
    return 0
  end

  while node do
    local kind = node:type()
    local sr, sc, er, ec = node:range()
    local is_string = kind == "string" or kind:match("_string$")
      or kind:match("string_literal$") or kind:match("string_expression$")
    if is_string or kind == "character_literal" or kind == "char_literal" then
      if not node:has_error() and er == row and ec == col + width
        and (sr < row or sc < col) then
        return width
      end
    end
    node = node:parent()
  end
  return 0
end

-- Call after Lazy's eager specs, before native exrc, so project settings win.
function M.setup()
  if not require("mvim.utils.nix").enabled("typing") then return end
  local capabilities = require("blink.cmp").get_lsp_capabilities({
    textDocument = { completion = { completionItem = { snippetSupport = false } } },
  })
  vim.lsp.config("*", { capabilities = capabilities })
end

function M.setup_keymaps()
  local keymap = require("mini.keymap")
  keymap.map_multistep("i", "<CR>", { "blink_accept", "nvimautopairs_cr" })
  keymap.map_multistep("i", "<BS>", { "nvimautopairs_bs" })
  keymap.map_multistep("i", "<Tab>", {
    "increase_indent",
    {
      condition = function() return true end,
      action = function()
        local width = closer_width()
        if width == 0 then return false end
        return string.rep("<Right>", width)
      end,
    },
  })
end

return M
