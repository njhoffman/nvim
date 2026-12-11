-- Colors of the current highlight groups, for the exporters

local M = {}

--- The first of the groups that has the attribute
---@param groups string|string[]
---@param attr "fg"|"bg"
---@return string|nil hex
function M.color(groups, attr)
  for _, group in ipairs(type(groups) == "table" and groups or { groups }) do
    local value = vim.api.nvim_get_hl(0, { name = group, link = false, create = false })[attr]
    if value then
      return ("#%06x"):format(value)
    end
  end
end

return M
