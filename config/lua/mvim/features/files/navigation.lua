local M = {}

-- Only intercept directories; native gf keeps its file/search-path semantics.
function M.gf()
  local text = vim.fn.expand("<cfile>")
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1
  -- Quoted directory names may contain spaces and non-ASCII characters.
  for start, _, path, finish in line:gmatch("()([\"'])(.-)%2()") do
    if start <= col and col < finish then
      text = path
      break
    end
  end
  local file = vim.api.nvim_buf_get_name(0)
  local bases = { file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd(), vim.fn.getcwd() }
  for _, base in ipairs(bases) do
    local path = vim.fn.fnamemodify(text:sub(1, 1) == "/" and text or base .. "/" .. text, ":p")
    if text ~= "" and vim.fn.isdirectory(path) == 1 then
      require("yazi").yazi(nil, path)
      return
    end
  end
  vim.cmd.normal({ tostring(vim.v.count1) .. "gf", bang = true })
end

function M.setup()
  if require("mvim.utils.nix").enabled("files") then
    vim.keymap.set("n", "gf", M.gf, { desc = "Open file or directory" })
  end
end

return M
