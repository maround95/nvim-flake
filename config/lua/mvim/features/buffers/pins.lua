local M = {}
local scope
local access_scope
-- Only unnamed-buffer identities and their positions are process-local.
local temporary = {}
local ranks

local function path(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  return name == "" and "" or vim.fs.normalize(name)
end

function M.ordinary(buf)
  if not vim.api.nvim_buf_is_valid(buf) then return false end
  local name = vim.api.nvim_buf_get_name(buf)
  return vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
    and not name:match("^%a[%w+.-]*://")
    and not vim.tbl_contains({ "snacks_dashboard", "DiffviewFiles", "codediff" }, vim.bo[buf].filetype)
end

-- Access another owning list without changing the editing scope, cwd or focus.
local function in_scope(owner, action)
  local previous = access_scope
  access_scope = owner
  local ok, result = pcall(action)
  access_scope = previous
  if not ok then error(result, 0) end
  return result
end

local function list(owner)
  return in_scope(owner or scope, function() return require("harpoon"):list() end)
end

local function changed()
  ranks = nil
  vim.cmd.redrawtabline()
end

function M.entries(owner)
  owner = owner or scope
  local entries = {}
  local files = list(owner)
  for i = 1, files:length() do
    local item = files:get(i)
    if item then entries[#entries + 1] = { value = item.value } end
  end
  local temps = {}
  for buf, position in pairs(temporary[owner] or {}) do
    if M.ordinary(buf) then temps[#temps + 1] = { buf = buf, position = position } end
  end
  table.sort(temps, function(a, b) return a.position < b.position end)
  for _, entry in ipairs(temps) do
    table.insert(entries, math.min(entry.position, #entries + 1), { buf = entry.buf })
  end
  return entries
end

-- Project the named subsequence directly into Harpoon; never retain a copy.
local function reorder(entries, owner)
  owner = owner or scope
  local files, temps = {}, {}
  for i, entry in ipairs(entries) do
    if entry.buf then temps[entry.buf] = i else files[#files + 1] = entry.value end
  end
  temporary[owner] = temps
  in_scope(owner, function()
    list(owner):resolve_displayed(files, #files)
    require("harpoon"):sync()
  end)
  changed()
end

function M.index(buf)
  if not M.ordinary(buf) then return end
  if not ranks then
    ranks = {}
    for i, entry in ipairs(M.entries()) do
      ranks[entry.buf or entry.value] = i
    end
  end
  return ranks[buf] or ranks[path(buf)]
end

function M.is_pinned(buf)
  return M.index(buf or vim.api.nvim_get_current_buf()) ~= nil
end

function M.toggle(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  if not M.ordinary(buf) then return end
  local entries, index = M.entries(), M.index(buf)
  if index then
    table.remove(entries, index)
  else
    entries[#entries + 1] = path(buf) == "" and { buf = buf } or { value = path(buf) }
  end
  reorder(entries)
end

function M.swap(a, b)
  local entries = M.entries()
  local left, right = M.index(a), M.index(b)
  if not left or not right then return end
  entries[left], entries[right] = entries[right], entries[left]
  reorder(entries)
end

local function select(entry, files)
  if not entry then return end
  if entry.buf then
    if M.ordinary(entry.buf) then vim.api.nvim_set_current_buf(entry.buf) end
  else
    local _, index = files:get_by_value(entry.value)
    if index then files:select(index) end
  end
end

function M.jump(index)
  select(M.entries()[index], list())
end

function M.menu()
  local files = list()
  vim.ui.select(M.entries(), {
    prompt = "Pins",
    format_item = function(entry)
      return entry.buf and ("[temporary unnamed #%d]"):format(entry.buf) or entry.value
    end,
  }, function(entry) select(entry, files) end)
end

function M.opts()
  return {
    settings = { key = function() return access_scope or scope end },
    default = {
      -- Absolute values avoid cwd-relative matching and navigation.
      get_root_dir = function() return access_scope or scope end,
      create_list_item = function(_, value)
        if not value then
          local buf = vim.api.nvim_get_current_buf()
          if not M.ordinary(buf) or path(buf) == "" then return end
          value = path(buf)
        end
        if value:sub(1, 1) ~= "/" then value = vim.fs.joinpath(access_scope or scope, value) end
        value = vim.fs.normalize(value)
        return { value = value, context = { row = 1, col = 0 } }
      end,
      -- bufadd uses literal paths, unlike upstream's pattern-based buffer lookup.
      select = function(item, _, options)
        if not item then return end
        options = options or {}
        if options.vsplit then vim.cmd.vsplit()
        elseif options.split then vim.cmd.split()
        elseif options.tabedit then vim.cmd.tabnew() end
        local buf = vim.fn.bufadd(item.value)
        vim.bo[buf].buflisted = true
        vim.api.nvim_set_current_buf(buf)
      end,
      -- Upstream's relative-path BufLeave handler does not match these values.
      BufLeave = function() end,
    },
  }
end

function M.setup()
  local function set_scope()
    scope = vim.fs.normalize(require("mvim.utils.root").get(vim.uv.cwd()))
    changed()
  end
  set_scope()
  local group = vim.api.nvim_create_augroup("mvim.pins", { clear = true })
  vim.api.nvim_create_autocmd("DirChanged", { group = group, callback = set_scope })
  vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout", "BufFilePost" }, {
    group = group,
    callback = function(ev)
      for key, temps in pairs(temporary) do
        if temps[ev.buf] then
          if ev.event == "BufFilePost" and M.ordinary(ev.buf) and path(ev.buf) ~= "" then
            local entries = M.entries(key)
            for _, entry in ipairs(entries) do
              if entry.buf == ev.buf then entry.buf, entry.value = nil, path(ev.buf) end
            end
            reorder(entries, key)
          else
            local position = temps[ev.buf]
            temps[ev.buf] = nil
            for buf, index in pairs(temps) do
              if index > position then temps[buf] = index - 1 end
            end
          end
        end
      end
      changed()
    end,
  })
  require("harpoon"):extend({
    ADD = changed, REMOVE = changed, REPLACE = changed, REORDER = changed, LIST_CHANGE = changed,
  })
end

return M
