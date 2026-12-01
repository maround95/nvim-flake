local map = vim.keymap.set

-- Better up/down
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

require("mvim.utils.navigation").setup()

-- Resize window using <ctrl> arrow keys
map("n", "<c-up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<c-down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<c-left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<c-right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- Move lines
map("n", "<a-d>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move down" })
map("n", "<a-u>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move up" })
map("i", "<a-d>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move down" })
map("i", "<a-u>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move up" })
map("v", "<a-d>", ":<c-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move down" })
map("v", "<a-u>", ":<c-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move up" })

-- System clipboard
map({ "n", "v" }, "<leader>p", [["+p]])
map({ "n", "v" }, "<leader>y", [["+y]])

-- Buffers
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to other buffer" })
map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to other buffer" })
map("n", "<leader>bd", function() Snacks.bufdelete.delete() end, { desc = "Delete buffer" })
map("n", "<leader>bD", "<cmd>:bd<cr>", { desc = "Delete buffer and window" })

local pins = require("mvim.utils.pins")
map("n", "<leader>bO", function()
  pins.unpin_others()
  Snacks.bufdelete.other()
end, { desc = "Delete other buffers (including pinned)" })
map("n", "<leader>bA", function()
  pins.unpin_all()
  Snacks.bufdelete.all()
end, { desc = "Delete all buffers (including pinned)" })

map("n", "<leader>bo", function()
  for _, bufnr in ipairs(pins.unpinned_bufs()) do
    if bufnr ~= vim.api.nvim_get_current_buf() then
      Snacks.bufdelete(bufnr)
    end
  end
end, { desc = "Delete other buffers (keep pinned)" })
map("n", "<leader>ba", function()
  for _, bufnr in ipairs(pins.unpinned_bufs()) do
    Snacks.bufdelete(bufnr)
  end
end, { desc = "Delete all buffers (keep pinned)" })


-- clear search and stop snippets on backspace
map({ "i", "n", "s" }, "<Backspace>", function()
  vim.cmd([[noh]])
  if vim.snippet then
    vim.snippet.stop()
  end
  return "<Backspace>"
end, { expr = true, desc = "Escape and clear hlsearch" })

-- Clear search, diff update and redraw
-- taken from runtime/lua/_editor.lua
map(
  "n",
  "<leader>ur",
  "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>",
  { desc = "Redraw / Clear hlsearch / Diff Update" }
)

-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next Search Result" })
map("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev Search Result" })
map("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

-- -- Undo break-points
-- map("i", ",", ",<c-g>u")
-- map("i", ".", ".<c-g>u")
-- map("i", ";", ";<c-g>u")

-- -- Keywordprg
-- map("n", "<leader>K", "<cmd>norm! K<cr>", { desc = "Keywordprg" })

-- Better indenting
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Location list & quickfix list
map("n", "<leader>xl", "<cmd>lopen<cr>", { desc = "Location List" })
map("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Quickfix List" })

-- commenting
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })

-- diagnostic
local diagnostic_goto = function(next, severity)
  return function()
    vim.diagnostic.jump({
      count = (next and 1 or -1) * vim.v.count1,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      float = true,
    })
  end
end
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "]d", diagnostic_goto(true), { desc = "Next Diagnostic" })
map("n", "[d", diagnostic_goto(false), { desc = "Prev Diagnostic" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Next Error" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Next Warning" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Prev Warning" })

-- git & lazygit
map("n", "<leader>gb", function()
  Snacks.picker.git_log_line()
end, { desc = "Git blame line" })
map({ "n", "x" }, "<leader>gB", function()
  Snacks.gitbrowse()
end, { desc = "Git browse (open)" })
map({ "n", "x" }, "<leader>gY", function()
  Snacks.gitbrowse({
    open = function(url)
      vim.fn.setreg("+", url)
    end,
    notify = false,
  })
end, { desc = "Git browse (copy)" })
if vim.fn.executable("lazygit") == 1 then
  map("n", "<leader>gg", function()
    Snacks.lazygit()
  end, { desc = "Lazygit" })
  map("n", "<leader>gf", function()
    Snacks.picker.git_log_file()
  end, { desc = "Git Current File History" })
  map("n", "<leader>gl", function()
    Snacks.picker.git_log()
  end, { desc = "Git log" })
end

-- windows
map("n", "<leader>w", "<c-w>", { desc = "Windows", remap = true })
map("n", "<leader>-", "<C-W>s", { desc = "Split window below", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split window right", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete window", remap = true })
map("n", "gf", function()
  local path = vim.fn.expand("<cfile>")
  local candidates = { path }
  if not vim.startswith(path, "/") then
    table.insert(candidates, 1, vim.fs.joinpath(vim.fn.expand("%:p:h"), path))
    table.insert(candidates, vim.fs.joinpath(vim.fn.getcwd(), path))
  end

  for _, candidate in ipairs(candidates) do
    if vim.fn.isdirectory(candidate) == 1 then
      vim.cmd("Yazi " .. vim.fn.fnameescape(candidate))
      return
    end
  end

  vim.cmd.normal({ "gf", bang = true })
end, { desc = "Open file or directory under cursor" })
Snacks.toggle.zoom():map("<leader>wm"):map("<leader>uz")
Snacks.toggle.zen():map("<leader>uZ")

-- tabs
map("n", "<leader><tab>l", "<cmd>tablast<cr>", { desc = "Last tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close other tabs" })
map("n", "<leader><tab>f", "<cmd>tabfirst<cr>", { desc = "First tab" })
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New tab" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous tab" })

-- toggle options
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.diagnostics():map("<leader>ud")

if vim.lsp.inlay_hint then
  Snacks.toggle.inlay_hints():map("<leader>uh")
end

-- formatting
vim.keymap.set({ "n", "v" }, "<leader>cf", function()
  vim.lsp.buf.format({
    async = true,
    bufnr = vim.api.nvim_get_current_buf(),
  })
end, {
  desc = "Format (Async)",
})

local function autoformat_toggle(bufonly)
  return Snacks.toggle({
    name = "autoformat (" .. (bufonly and "buffer" or "global") .. ")",
    get = function()
      local buf = vim.api.nvim_get_current_buf()
      if not bufonly or vim.b[buf].autoformat == nil then
        return vim.g.autoformat
      end
      return vim.b[buf].autoformat
    end,
    set = function(state)
      local buf = vim.api.nvim_get_current_buf()
      if bufonly then
        vim.b[buf].autoformat = state
      else
        vim.g.autoformat = state
        vim.b[buf].autoformat = nil
      end

      local global = vim.g.autoformat
      local buffer = state

      local lines = {
        "# Autoformat Status",
        "- [" .. (global and "x" or " ") .. "] Global: " .. (global and "**Enabled**" or "**Disabled**"),
        "- [" .. (buffer and "x" or " ") .. "] Buffer: " .. (buffer and "**Enabled**" or "**Disabled**"),
      }

      Snacks.notify[buffer and "info" or "warn"](
        table.concat(lines, "\n"),
        { title = "Autoformat " .. (buffer and "Enabled" or "Disabled") }
      )
    end,
  })
end

autoformat_toggle(false):map("<leader>uF") -- Global autoformat
autoformat_toggle(true):map("<leader>uf")  -- Per-buffer autoformat

-- Clipboard toggle
local function clipboard_toggle()
  return Snacks.toggle({
    name = "OS Clipboard",
    get = function()
      return vim.api.nvim_get_option_value("clipboard", {}) == "unnamedplus"
    end,
    set = function(state)
      if state then
        vim.opt.clipboard = "unnamedplus"
      else
        vim.opt.clipboard = ""
      end
    end,
  })
end

clipboard_toggle():map("<leader>uy")

-- Move contents of copy register to unnamedplus (system)
vim.keymap.set("n", "<leader>Y", function()
  vim.fn.setreg("+", vim.fn.getreg('"'), vim.fn.getregtype('"'))
end)
