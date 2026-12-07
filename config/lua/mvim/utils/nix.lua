local M = {}
local info = require("nix-info")

-- Literal feature paths only; dependencies remain explicit at the call site.
function M.enabled(...)
  local path = { "info", "features", ... }
  path[#path + 1] = "enable"
  return info(false, unpack(path)) == true
end

function M.path(name, placement)
  placement = placement or "lazy"
  local path = info(nil, "plugins", placement, name)
  assert(path, ("Nix plugin %q is not declared in plugins.%s"):format(name, placement))
  return path
end

return M
