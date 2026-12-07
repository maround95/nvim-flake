local M = {}

-- .git may be a directory or a worktree pointer file. Never follow it to
-- common Git storage: consumers need the checked-out tree, not the repository.
function M.get(path)
  path = path or vim.api.nvim_buf_get_name(0)
  local cwd = vim.uv.cwd()
  if path == "" then path = cwd end
  return vim.fs.root(path, ".git") or cwd
end

return M
