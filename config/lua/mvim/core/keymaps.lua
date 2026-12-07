-- Load before Lazy/mini.ai: these are Neovim 0.12's native callbacks.
local grow = assert(vim.fn.maparg("an", "x", false, true).callback, "Native Visual an is required")
local shrink = assert(vim.fn.maparg("in", "x", false, true).callback, "Native Visual in is required")
vim.keymap.set("x", "<C-Space>", grow, { desc = "Grow native selection" })
vim.keymap.set("x", "<BS>", shrink, { desc = "Shrink native selection" })
vim.keymap.set("n", "<C-Space>", "v<C-Space>", { remap = true, desc = "Start native selection" })

local map = vim.keymap.set
for _, key in ipairs({ "j", "k" }) do
  map({ "n", "x" }, key, function()
    return vim.v.count == 0 and "g" .. key or key
  end, { expr = true, desc = "Display row or counted line " .. key })
end
map("x", "<", "<gv", { desc = "Indent left and retain selection" })
map("x", ">", ">gv", { desc = "Indent right and retain selection" })

map({ "n", "x" }, "<leader>y", '"+y', { desc = "Copy to OS clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from OS clipboard" })
map("n", "<leader>Y", function()
  vim.fn.setreg("+", vim.fn.getreg('"', 1, true), vim.fn.getregtype('"'))
end, { desc = "Export unnamed register to OS clipboard" })
map("n", "<leader>uy", function()
  vim.o.clipboard = vim.o.clipboard == "" and "unnamedplus" or ""
end, { desc = "Toggle OS clipboard routing (including deletes)" })
map("n", "<leader>uw", function() vim.wo.wrap = not vim.wo.wrap end, { desc = "Toggle wrap" })
map("n", "<leader>us", function() vim.wo.spell = not vim.wo.spell end, { desc = "Toggle spell" })

require("mvim.utils.navigation").setup()
map("n", "<leader>w", "<C-w>", { remap = true, desc = "Native window actions" })
map("n", "<leader>-", "<Cmd>split<CR>", { desc = "Split below" })
map("n", "<leader>|", "<Cmd>vsplit<CR>", { desc = "Split right" })
for key, command in pairs({
  Left = "vertical resize -2", Right = "vertical resize +2",
  Up = "resize +2", Down = "resize -2",
}) do
  map("n", "<C-" .. key .. ">", "<Cmd>" .. command .. "<CR>", { desc = "Resize window " .. key:lower() })
end

local function close_tabs(others)
  local current = vim.api.nvim_get_current_tabpage()
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    if (others and tab ~= current) or (not others and tab == current) then
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
        if vim.bo[vim.api.nvim_win_get_buf(win)].modified then
          vim.notify("Save modified buffers before closing tabs", vim.log.levels.WARN)
          return
        end
      end
    end
  end
  if others then vim.cmd.tabonly() else vim.cmd.tabclose() end
end
for key, command in pairs({
  ["<Tab>"] = "tabnew", ["["] = "tabprevious", ["]"] = "tabnext",
  f = "tabfirst", l = "tablast",
}) do
  map("n", "<leader><Tab>" .. key, "<Cmd>" .. command .. "<CR>", { desc = command })
end
map("n", "<leader><Tab>d", function() close_tabs(false) end, { desc = "Close tab (modified-buffer guard)" })
map("n", "<leader><Tab>o", function() close_tabs(true) end, { desc = "Close other tabs (modified-buffer guard)" })

-- :move retains marks/registers; native indentation follows the moved lines.
for key, sign in pairs({ u = -1, d = 1 }) do
  map("n", "<M-" .. key .. ">", function()
    local line = vim.fn.line(".")
    local destination = math.max(1, math.min(vim.fn.line("$"), line + sign * vim.v.count1))
    if destination == line then return end
    vim.cmd.move(tostring(destination - (sign < 0 and 1 or 0)))
    vim.cmd.normal({ "==", bang = true })
  end, { desc = "Move line " .. (sign < 0 and "up" or "down") })
  map("x", "<M-" .. key .. ">", function()
    local count = vim.v.count1
    local first, last = vim.fn.line("v"), vim.fn.line(".")
    first, last = math.min(first, last), math.max(first, last)
    count = math.min(count, sign < 0 and first - 1 or vim.fn.line("$") - last)
    if count == 0 then return end
    local target = sign < 0 and first - count - 1 or last + count
    vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
    vim.cmd({ cmd = "move", range = { first, last }, args = { tostring(target) } })
    vim.cmd.normal({ "gv=gv", bang = true })
  end, { desc = "Move selection " .. (sign < 0 and "up" or "down") })
  map("i", "<M-" .. key .. ">", "<C-o><M-" .. key .. ">", { remap = true, desc = "Move line from Insert" })
end
