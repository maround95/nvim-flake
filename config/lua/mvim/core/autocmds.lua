-- Register native ftplugins/indent first so our FileType adjustments run last.
vim.cmd("filetype plugin indent on")
local map = vim.keymap.set
local group = vim.api.nvim_create_augroup("mvim.core", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})
vim.api.nvim_create_autocmd({ "FocusGained", "TermLeave", "TermClose" }, {
  group = group,
  callback = function()
    if vim.fn.mode() == "n" and vim.fn.getcmdwintype() == "" then vim.cmd.checktime() end
  end,
})
vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" or vim.v.this_session ~= "" or vim.fn.line(".") ~= 1 then return end
    -- Explicit +line / +command launch requests take precedence.
    for _, arg in ipairs(vim.v.argv) do
      if arg:sub(1, 1) == "+" or arg == "-c" then return end
    end
    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    if mark[1] > 1 and mark[1] <= vim.api.nvim_buf_line_count(event.buf) then
      vim.cmd.normal({ 'g`"', bang = true })
    end
  end,
})
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(event)
    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
    local ft = vim.bo[event.buf].filetype
    if vim.tbl_contains({ "json", "jsonc", "json5" }, ft) then vim.opt_local.conceallevel = 0 end
    if vim.tbl_contains({ "help", "qf", "man", "checkhealth" }, ft) then
      map("n", "q", "<Cmd>close<CR>", { buffer = event.buf, desc = "Close special window" })
    end
  end,
})
vim.api.nvim_create_autocmd("CmdwinEnter", {
  group = group,
  callback = function(event)
    map("n", "q", "<Cmd>quit<CR>", { buffer = event.buf, desc = "Close command window" })
  end,
})
