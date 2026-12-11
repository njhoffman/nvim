local state = require("action-hints.state")

local timer_id = nil
local function debounce(func, delay)
  return function(...)
    if timer_id then
      vim.fn.timer_stop(timer_id)
    end
    local args = { ... }
    timer_id = vim.fn.timer_start(delay, function()
      func(unpack(args))
    end)
  end
end

local failed = {}

local function throttle(func, delay, config, name)
  if state.timers[name] then
    return
  end
  state.timers[name] = vim.fn.timer_start(delay, function()
    -- local args = { ... }
    vim.schedule(function()
      local ok, err = pcall(func, config)
      -- once per provider: this runs on every cursor move
      if not ok and not failed[name] then
        failed[name] = true
        vim.notify("action-hints " .. tostring(name) .. ": " .. err, vim.log.levels.WARN)
      end
    end)
    vim.fn.timer_stop(state.timers[name])
    state.timers[name] = nil
  end)
end

local supports_method = function(method)
  local bufnr = vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr })
  for _, client in pairs(clients) do
    if client.server_capabilities[method] then
      return true
    end
  end
  return false
end

local function is_cursor_on_whitespace()
  local bufnr = vim.api.nvim_get_current_buf()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local line = vim.api.nvim_buf_get_lines(bufnr, cursor[1] - 1, cursor[1], false)[1]
  local char = line:sub(cursor[2] + 1, cursor[2] + 1)
  return char:match("^%s$") ~= nil
end

return {
  debounce = debounce,
  throttle = throttle,
  supports_method = supports_method,
  is_cursor_on_whitespace = is_cursor_on_whitespace,
}
