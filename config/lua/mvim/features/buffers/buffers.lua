local M = {}
local pins = require("mvim.features.buffers.pins")

local function visible()
  return require("cokeline.buffers").get_visible()
end

function M.step(direction)
  local buffers = visible()
  if #buffers == 0 then return end
  local index = direction > 0 and 0 or 1
  for i, buf in ipairs(buffers) do
    if buf.is_focused then index = i; break end
  end
  buffers[(index - 1 + direction * vim.v.count1) % #buffers + 1]:focus()
end

function M.move(direction)
  local buffers = visible()
  for i, buf in ipairs(buffers) do
    if buf.is_focused then
      local target = buffers[i + direction * vim.v.count1]
      if not target then return end
      if pins.is_pinned(buf.number) and pins.is_pinned(target.number) then
        pins.swap(buf.number, target.number)
      elseif not pins.is_pinned(buf.number) and not pins.is_pinned(target.number) then
        require("cokeline.buffers").move_buffer(buf, target._valid_index)
      end
      return
    end
  end
end

function M.delete(native)
  local buf = vim.api.nvim_get_current_buf()
  if not pins.ordinary(buf) then return end
  if native then
    vim.cmd.bdelete({ count = buf, mods = { confirm = true } })
  else
    require("snacks.bufdelete").delete(buf)
  end
end

function M.bulk(others, include_pins)
  local current = vim.api.nvim_get_current_buf()
  local targets = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if pins.ordinary(buf) and (not others or buf ~= current) and (include_pins or not pins.is_pinned(buf)) then
      targets[#targets + 1] = buf
    end
  end
  -- Refuse the whole operation rather than partially deleting around unsaved text.
  for _, buf in ipairs(targets) do
    if vim.bo[buf].modified then
      vim.notify("Save or discard modified buffers before bulk deletion", vim.log.levels.WARN)
      return
    end
  end
  for _, buf in ipairs(targets) do
    require("snacks.bufdelete").delete(buf)
  end
end

function M.opts()
  return {
    buffers = {
      filter_valid = function(buf) return pins.ordinary(buf.number) end,
      new_buffers_position = function(a, b)
        local left, right = pins.index(a.number), pins.index(b.number)
        if left or right then return (left or math.huge) < (right or math.huge) end
        if a._valid_index > 0 and b._valid_index > 0 then return a._valid_index < b._valid_index end
        if (a._valid_index > 0) ~= (b._valid_index > 0) then return a._valid_index > 0 end
        return a.number < b.number
      end,
    },
    -- Upstream drag reordering bypasses Harpoon; keyboard moves own pin changes.
    mappings = { disable_mouse = true },
    components = {
      { text = function(buf)
        local index = pins.index(buf.number)
        return index and (" " .. index .. (buf.path == "" and "~ " or "* ")) or " "
      end },
      { text = function(buf)
        return buf.path == "" and ("[Unnamed #%d]"):format(buf.number) or buf.unique_prefix .. buf.filename
      end, bold = function(buf) return buf.is_focused end },
      { text = function(buf) return buf.is_modified and " + " or " " end },
    },
  }
end

function M.setup()
  local function map(key, action, desc) vim.keymap.set("n", key, action, { desc = desc }) end
  for _, key in ipairs({ "H", "[b" }) do map(key, function() M.step(-1) end, "Previous visible buffer") end
  for _, key in ipairs({ "L", "]b" }) do map(key, function() M.step(1) end, "Next visible buffer") end
  map("<leader>b<", function() M.move(-1) end, "Move buffer left")
  map("<leader>b>", function() M.move(1) end, "Move buffer right")
  map("<leader>bp", pins.toggle, "Toggle pin")
  map("<leader>bP", pins.menu, "Ordered pins")
  map("<leader>hh", function()
    local harpoon = require("harpoon")
    harpoon.ui:toggle_quick_menu(harpoon:list())
  end, "Edit Harpoon pins")
  for i = 1, 5 do map("<leader>" .. i, function() pins.jump(i) end, "Pin " .. i) end
  map("<leader>bd", function() M.delete(false) end, "Delete buffer preserving layout")
  map("<leader>bD", function() M.delete(true) end, "Delete buffer (native)")
  map("<leader>bo", function() M.bulk(true, false) end, "Delete other unpinned buffers")
  map("<leader>ba", function() M.bulk(false, false) end, "Delete all unpinned buffers")
  map("<leader>bO", function() M.bulk(true, true) end, "Delete other buffers including pins")
  map("<leader>bA", function() M.bulk(false, true) end, "Delete all buffers including pins")
end

return M
