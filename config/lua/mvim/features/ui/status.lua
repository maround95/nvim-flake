local M = {}
local files, errors, workspace_errors = {}, {}, {}

local function update_errors()
  workspace_errors = {}
  for buf, count in pairs(errors) do
    local file = files[buf]
    if file then
      workspace_errors[file.root] = (workspace_errors[file.root] or 0) + count
    end
  end
end

local function escape(text)
  return text:gsub("%%", "%%%%")
end

local function update_file(buf)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  local name = vim.api.nvim_buf_get_name(buf)
  local root = require("mvim.utils.root").get(name)
  local prefix = root:gsub("/$", "") .. "/"
  files[buf] = {
    root = root,
    label = escape(root == "/" and "/" or vim.fs.basename(root)),
    filename = escape(name == "" and "[No Name]"
      or (vim.startswith(name, prefix) and name:sub(#prefix + 1) or name)),
  }
end

function M.setup()
  files, errors = {}, {}
  local group = vim.api.nvim_create_augroup("mvim_status", { clear = true })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do update_file(buf) end
  for _, diagnostic in ipairs(vim.diagnostic.get(nil, { severity = vim.diagnostic.severity.ERROR })) do
    errors[diagnostic.bufnr] = (errors[diagnostic.bufnr] or 0) + 1
  end
  update_errors()
  vim.api.nvim_create_autocmd({ "BufEnter", "BufFilePost" }, {
    group = group,
    callback = function(ev)
      update_file(ev.buf)
      update_errors()
    end,
  })
  vim.api.nvim_create_autocmd("DirChanged", {
    group = group,
    callback = function()
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do update_file(buf) end
      update_errors()
    end,
  })
  vim.api.nvim_create_autocmd("DiagnosticChanged", {
    group = group,
    callback = function(ev)
      update_file(ev.buf)
      errors[ev.buf] = 0
      for _, diagnostic in ipairs(ev.data.diagnostics) do
        if diagnostic.severity == vim.diagnostic.severity.ERROR then
          errors[ev.buf] = errors[ev.buf] + 1
        end
      end
      update_errors()
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(ev)
      files[ev.buf], errors[ev.buf] = nil, nil
      update_errors()
    end,
  })
end

function M.opts()
  local function current()
    return files[vim.api.nvim_get_current_buf()] or {}
  end
  return {
    options = {
      theme = "auto",
      icons_enabled = false,
      globalstatus = true,
      component_separators = "",
      section_separators = "",
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = { function() return current().label or "" end, "branch", "diff" },
      lualine_c = {
        function()
          return (current().filename or "[No Name]") .. (vim.bo.modified and " [+]" or "")
        end,
        function()
          local count = workspace_errors[current().root] or 0
          return count > 0 and ("E:" .. count) or ""
        end,
        function()
          local register = vim.fn.reg_recording()
          return register ~= "" and ("recording @" .. register) or ""
        end,
      },
      lualine_x = { "filetype", { "tabs", mode = 0 } },
      lualine_y = { "location", "progress" },
      lualine_z = { function() return os.date("%H:%M") end },
    },
  }
end

return M
