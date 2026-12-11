-- Reads and writes the DevDocs registry, index and lockfile, and removes docs.

local M = {}

local config = require("modules.devdocs2.config")

---@param registry string
M.write_registry = function(registry)
  config.paths.registry:write(registry, "w")
end

---@param index IndexTable
M.write_index = function(index)
  local encoded = vim.fn.json_encode(index)
  config.paths.index:write(encoded, "w")
end

---@param lockfile LockTable
M.write_lockfile = function(lockfile)
  local encoded = vim.fn.json_encode(lockfile)
  config.paths.lock:write(encoded, "w")
end

---@return RegistryEntry[]?
M.read_registry = function()
  if not config.paths.registry:exists() then
    return
  end
  local buf = config.paths.registry:read()
  return vim.fn.json_decode(buf)
end

---@return IndexTable?
M.read_index = function()
  if not config.paths.index:exists() then
    return
  end
  local buf = config.paths.index:read()
  return vim.fn.json_decode(buf)
end

---@return LockTable?
M.read_lockfile = function()
  if not config.paths.lock:exists() then
    return
  end
  local buf = config.paths.lock:read()
  return vim.fn.json_decode(buf)
end

---@param alias string
M.remove_docs = function(alias)
  local doc_path = config.paths.docs_dir:joinpath(alias)
  doc_path:rm({ recursive = true })
end

return M
