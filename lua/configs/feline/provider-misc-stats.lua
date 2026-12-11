--  󰞋   󰘥
-- { filetype = "markdown", icon = "", id = 3, level = "INFO", message = { "Live commands", "   ➜ `Norm <keys>`", "   ➜ `5Reg a`", "   ➜ `G/^$/d`", "   ➜ `%Spattern/replace`" }, render = <function 3>, time = 1707851316, title = { "format", "13:08:36" } }

-- pending = require("notify").pending(),
-- history = #(require("notify").history({ include_hidden = true }) or {}),
-- -- { filetype = "markdown", icon = "", id = 3, level = "INFO", message = { "Live commands", "   ➜ `Norm <keys>`", "   ➜ `5Reg a`", "   ➜ `G/^$/d`", "   ➜ `%Spattern/replace`" }, render = <function 3>, time = 1707851316, title = { "format", "13:08:36" } }
-- noice = require("noice").api.history.count(),

-- ## getting cpu usage
-- # Sample every 1 second for 10 samples, then average
-- pidstat -p <pid> 1 10

-- # Read CPU time at start
-- start=$(cat /proc/<pid>/stat | awk '{print $14+$15}')
-- start_total=$(cat /proc/stat | head -1 | awk '{print $2+$3+$4+$5+$6+$7+$8}')
-- sleep 10  # monitoring period
-- # Read CPU time at end
-- end=$(cat /proc/<pid>/stat | awk '{print $14+$15}')
-- end_total=$(cat /proc/stat | head -1 | awk '{print $2+$3+$4+$5+$6+$7+$8}')
-- # Calculate percentage
-- echo "scale=2; 100 * ($end - $start) / ($end_total - $start_total)" | bc

local cached_result = ""
local last_update = 0
local THROTTLE_MS = 100

local misc_stats = function()
  local now = vim.uv.now()
  if now - last_update < THROTTLE_MS and cached_result ~= "" then
    return cached_result
  end

  last_update = now

  local noice = package.loaded["noice"] and require("noice").api.history.count() or 0
  local pending = package.loaded["notify"] and require("notify").pending() or 0
  local history = package.loaded["notify"]
    and #(require("notify").history({ include_hidden = true }) or {})

  local animate = vim.b.minianimate_disable == true and "   " or "  "

  local notif = {
    pending = pending > 0 and " (" .. tostring(pending) .. ")" or "",
    history = tostring(history),
    noice = tostring(noice),
  }

  cached_result = require("utils.copilot_label").get()
    .. animate
    -- .. "   "
    .. notif.noice
    .. ":"
    .. notif.history
    .. notif.pending
  return cached_result
end

-- " 󰘥 " .. notif.pending

return {
  provider = misc_stats,
  name = "misc_stats",
}
