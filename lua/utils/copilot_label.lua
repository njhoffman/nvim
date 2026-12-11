--- The statusline's three-character Copilot label, in insert mode:
--- " * " waiting for a suggestion, " 1 " one is shown, " 0 " none, " ! " signed out or another error.
local M = {}

local BLANK = "   "

--- @return string
function M.get()
  local status = package.loaded["copilot.status"]
  if not status or not vim.api.nvim_get_mode().mode:match("^[iR]") then
    return BLANK
  end
  local state = status.data.status
  if state == "InProgress" then
    return " * "
  elseif state == "Error" or state == "Warning" then
    return " ! "
  end
  local suggestion = package.loaded["copilot.suggestion"]
  return suggestion and suggestion.is_visible() and " 1 " or " 0 "
end

return M
