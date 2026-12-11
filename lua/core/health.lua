-- :checkhealth core: config files, external tools and modules that hide a plugin's.

local M = {}

local tools = { "git", "rg", "fd", "tmux", "stylua", "node", "curl", "fzf" }

--- Modules of `config` that an installed plugin has at the same path: the config's copy wins.
---@param config string the config directory
---@param plugins string the directory holding the installed plugins
---@return table<string, string[]> plugins by top-level module name
M.shadowed = function(config, plugins)
  local own = {}
  for path, kind in vim.fs.dir(config .. "/lua", { depth = 10 }) do
    if kind == "file" and path:find("%.lua$") then
      local name = path:match("^[^/]+"):gsub("%.lua$", "")
      own[name] = own[name] or {}
      -- x.lua and x/init.lua are the same module
      local module = path:gsub("%.lua$", ""):gsub("/init$", "")
      table.insert(own[name], module .. ".lua")
      table.insert(own[name], module .. "/init.lua")
    end
  end

  local shadowed = {}
  for plugin in vim.fs.dir(plugins) do
    local lua = plugins .. "/" .. plugin .. "/lua/"
    for entry in vim.fs.dir(lua) do
      local name = entry:gsub("%.lua$", "")
      local hidden = vim.iter(own[name] or {}):any(function(path)
        return vim.uv.fs_stat(lua .. path) ~= nil
      end)
      shadowed[name] = shadowed[name] or (hidden and {} or nil)
      if hidden and not vim.list_contains(shadowed[name], plugin) then
        table.insert(shadowed[name], plugin)
      end
    end
  end
  return shadowed
end

--- Each entry of `map` as a message, in name order.
local function report(map, format, level, none)
  local names = vim.tbl_keys(map)
  table.sort(names)
  for _, name in ipairs(names) do
    level(format(name, map[name]))
  end
  if #names == 0 then
    vim.health.ok(none)
  end
end

M.check = function()
  local state = require("utils.lazy.state")

  vim.health.start("Plugin config files")
  report(state.errors, function(name, err)
    return name .. ": " .. (type(err) == "string" and err or vim.inspect(err))
  end, vim.health.error, "no errors")
  report(state.configs_replaced, function(name, dropped)
    return ("lua/configs/%s replaces the spec's %s"):format(name, table.concat(dropped, " and "))
  end, vim.health.warn, "no spec settings are ignored")

  vim.health.start("External tools")
  for _, tool in ipairs(tools) do
    if vim.fn.executable(tool) == 1 then
      vim.health.ok(tool)
    else
      vim.health.warn(tool .. " not found")
    end
  end

  vim.health.start("Modules that hide a plugin's")
  local shadowed = M.shadowed(vim.fn.stdpath("config"), vim.fn.stdpath("data") .. "/lazy")
  report(shadowed, function(name, plugins)
    return ("lua/%s hides %s"):format(name, table.concat(plugins, ", "))
  end, vim.health.info, "none")
end

return M
