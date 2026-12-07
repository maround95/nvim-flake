local M = {}

function M.open()
  local left, right = vim.env.MVIM_DIFF_LEFT, vim.env.MVIM_DIFF_RIGHT
  if not left or not right then
    error("Use mvim-diff LEFT RIGHT for a dedicated comparison")
  end
  vim.env.MVIM_DIFF_LEFT, vim.env.MVIM_DIFF_RIGHT = nil, nil

  local ok, err = pcall(function()
    assert(require("mvim.utils.nix").enabled("gitReview"), "Git review is disabled")
    assert(not left:find("\\", 1, true) and not right:find("\\", 1, true),
      "CodeDiff treats literal backslashes as separators; use paths without backslashes")
    local a, b = vim.uv.fs_stat(left), vim.uv.fs_stat(right)
    assert(a and b, "Both comparison paths must exist")
    assert(a.type == b.type and (a.type == "file" or a.type == "directory"), "Compare two files or two directories")
    if a.type == "directory" then
      -- Upstream expands directory operands; reject names it could transform.
      assert(not left:find("[$`*?%[{}]") and not right:find("[$`*?%[{}]"),
        "CodeDiff expands directory paths; use names without $, `, *, ?, [, { or }")
    end
    require("lazy").load({ plugins = { "codediff.nvim" } })
    vim.api.nvim_cmd({
      cmd = "CodeDiff",
      args = { a.type == "directory" and "dir" or "file", left, right, "--exit-on-close" },
      magic = { file = false, bar = false },
    }, {})
  end)
  if not ok then
    vim.api.nvim_err_writeln(tostring(err))
    vim.cmd.cquit()
  end
end

return M
