-- Small helpers: option setting, abbreviations, splitting and writing a file.

local utils = {}

function utils.opt(o, v, scopes)
  scopes = scopes or { vim.o }
  for _, s in ipairs(scopes) do
    s[o] = v
  end
end

-- Iterator that splits a string o a given delimiter
utils.split = function(str, delim)
  delim = delim or "%s"
  return string.gmatch(str, string.format("[^%s]+", delim))
end

-- A command-line abbreviation that expands only as the first word after `:`, not in searches
utils.cmdAbbr = function(lhs, rhs)
  vim.keymap.set("ca", lhs, function()
    return vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == lhs and rhs or lhs
  end, { expr = true })
end

-- An insert mode abbreviation in the current buffer only
utils.ftAbbr = function(lhs, rhs)
  vim.keymap.set("ia", lhs, rhs, { buffer = true })
end

---@param str string
---@param filePath string line(s) to add
---@param mode "w"|"a" -- write or append
---@return string|nil error
---@nodiscard
utils.writeToFile = function(filePath, str, mode)
  local file, error = io.open(filePath, mode)
  if not file then
    return error
  end
  file:write(str .. "\n")
  file:close()
end

return utils
