-- Compares the scopes the bat export covers with those of a complete .tmTheme

local M = {}

---@param xml string
---@return string[] sorted, without duplicates
function M.parse(xml)
  local seen = {}
  for list in xml:gmatch("<key>scope</key>%s*<string>(.-)</string>") do
    list = list:gsub("&gt;", ">"):gsub("&lt;", "<"):gsub("&amp;", "&")
    for scope in list:gmatch("[^,]+") do
      seen[vim.trim(scope)] = true
    end
  end
  seen[""] = nil
  local scopes = vim.tbl_keys(seen)
  table.sort(scopes)
  return scopes
end

--- The highlight group that colors a scope: a theme's rule for "keyword" also covers
--- "keyword.operator", unless a longer rule matches.
---@param scope string
---@param groups table<string, string> scope -> group
---@return string group, "" when nothing covers it
function M.guess(scope, groups)
  -- In a selector such as "meta.class variable" the last part is what gets colored
  local part = scope:match("(%S+)$") or scope
  while part do
    if groups[part] then
      return groups[part]
    end
    part = part:match("^(.+)%.[^.]+$")
  end
  return ""
end

---@param map table<string, string> highlight group -> comma-separated scopes
---@param xml string a .tmTheme
---@return string[] lines Lua source: the map used, then the theme's scopes with a best guess for each
function M.report(map, xml)
  local groups, ours = {}, {}
  for group, list in vim.spairs(map) do
    for scope in list:gmatch("[^,]+") do
      groups[vim.trim(scope)] = groups[vim.trim(scope)] or group
    end
    table.insert(ours, ("  %s = %q,"):format(group, list))
  end
  local theirs, missing = {}, 0
  for _, scope in ipairs(M.parse(xml)) do
    local guess = M.guess(scope, groups)
    missing = missing + (guess == "" and 1 or 0)
    table.insert(theirs, ("  [%q] = %q,"):format(scope, guess))
  end
  local lines = { "-- Highlight group -> scopes, as the bat export uses them", "local used = {" }
  vim.list_extend(lines, ours)
  vim.list_extend(lines, {
    "}",
    "",
    ('-- The theme\'s %d scopes -> the group that colors each. %d have none (""): add them to M.scope_map'):format(
      #theirs,
      missing
    ),
    "-- in lua/core/commands/colorscheme_export.lua.",
    "local theme = {",
  })
  vim.list_extend(lines, theirs)
  vim.list_extend(lines, { "}", "", "return { used = used, theme = theme }" })
  return lines
end

return M
