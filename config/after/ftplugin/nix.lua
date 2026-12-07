vim.opt_local.iskeyword:remove("-")
vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. "\nsetlocal iskeyword<"
