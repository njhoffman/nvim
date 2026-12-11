--- Misc stats component.
--- Shows the Copilot label, animate toggle, and noice/notify counts.
--- Throttled at a configurable interval (default 100ms).
---@module "bars.components.misc_stats"

local M = {}

local cached_result = ""
local last_update = 0
local THROTTLE_MS = 100

--- Returns the misc stats for the statusline.
---@param buffer integer
---@param window integer
---@return string
M.value = function(buffer, window)
  ---|fS

  local now = vim.uv.now()

  if now - last_update < THROTTLE_MS and cached_result ~= "" then
    return cached_result
  end

  last_update = now

  local noice_count = package.loaded["noice"] and require("noice").api.history.count() or 0
  local pending = package.loaded["notify"] and require("notify").pending() or 0
  local history = package.loaded["notify"]
      and #(require("notify").history({ include_hidden = true }) or {})
    or 0

  local animate = vim.b.minianimate_disable == true and "   " or "  "

  local pending_str = pending > 0 and " (" .. tostring(pending) .. ")" or ""

  cached_result = require("utils.copilot_label").get()
    .. animate
    .. tostring(noice_count)
    .. ":"
    .. tostring(history)
    .. pending_str

  return cached_result

  ---|fE
end

return M
