local M = {}
local stopped = false

local function valid(name)
  return #name <= 64 and name:match("^[%w][%w _-]*$") ~= nil
end

local function confirm(prompt, action)
  vim.ui.select({ "Cancel", "Confirm" }, { prompt = prompt }, function(choice)
    if choice == "Confirm" then action() end
  end)
end

function M.setup()
  local group = vim.api.nvim_create_augroup("mvim.sessions", { clear = true })
  vim.api.nvim_create_autocmd("StdinReadPre", {
    group = group,
    callback = function() stopped = true end,
  })
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    nested = true,
    callback = function()
      -- mini.sessions updates active sessions; only bootstrap an inactive one.
      if stopped or vim.o.diff or vim.v.this_session ~= "" then return end
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
          and vim.api.nvim_buf_get_name(buf) ~= ""
          and not vim.tbl_contains({ "gitcommit", "gitrebase" }, vim.bo[buf].filetype)
        then
          M.save()
          return
        end
      end
    end,
  })
end

function M.save_as()
  vim.ui.input({ prompt = "Session name: ", default = "default" }, function(name)
    if name == nil then return end
    if not valid(name) then
      vim.notify("Session names: 1–64 letters, digits, spaces, _ or -; start with a letter or digit.",
        vim.log.levels.WARN)
      return
    end
    local sessions = require("mini.sessions")
    local file = name .. ".vim"
    local path = sessions.config.directory .. "/" .. file
    local function write()
      sessions.write(file, { force = true })
      stopped = false
    end
    if vim.uv.fs_lstat(path) then
      confirm("Overwrite session " .. name .. "?", write)
    else
      write()
    end
  end)
end

function M.save()
  local name
  if vim.v.this_session == "" then name = "default.vim" end
  require("mini.sessions").write(name, { force = true })
  stopped = false
end

function M.restore()
  require("mini.sessions").select("read")
end

function M.latest()
  require("mini.sessions").read()
end

function M.delete()
  require("mini.sessions").select("delete")
end

function M.stop()
  stopped = true
  vim.v.this_session = ""
end

return M
