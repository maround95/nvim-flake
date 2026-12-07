local M = {}

function M.setup()
  for key, direction in pairs({ h = "LEFT", j = "DOWN", k = "UP", l = "RIGHT" }) do
    vim.keymap.set("n", "<M-" .. key .. ">", function()
      local win = vim.api.nvim_get_current_win()
      vim.cmd.wincmd(key)
      if vim.api.nvim_get_current_win() ~= win then return end
      local executable = vim.env["MVIM_NAV_" .. direction]
      if not executable or executable == "" then return end
      if vim.fn.executable(executable) ~= 1 then
        vim.notify("Navigation executable is unavailable: " .. executable, vim.log.levels.ERROR)
        return
      end
      vim.system({ executable }, {}, function(result)
        if result.code ~= 0 then
          vim.schedule(function()
            vim.notify("Navigation failed: " .. executable .. "\n" .. result.stderr, vim.log.levels.ERROR)
          end)
        end
      end)
    end, { desc = "Navigate editor/host " .. direction:lower() })
  end
end

return M
