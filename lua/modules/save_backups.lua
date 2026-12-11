-- Deletes old save backups (core.autocommands.misc writes one per save, named <path>-YYYYMMDDhhmm).

local M = {}

M.max_days = 90

--- Goes by the time in the name: the file's own date is that of the version it holds, which can be
--- years older than the backup. Files named any other way stay.
---@param dir string
---@param now? integer epoch seconds
---@return integer deleted
function M.prune(dir, now)
  local cutoff = os.date("%Y%m%d%H%M", (now or os.time()) - M.max_days * 24 * 60 * 60)
  local deleted = 0
  for name, kind in vim.fs.dir(dir) do
    local stamp = name:match("%-(20%d%d%d%d%d%d%d%d%d%d)$")
    if kind == "file" and stamp and stamp < cutoff and vim.uv.fs_unlink(dir .. "/" .. name) then
      deleted = deleted + 1
    end
  end
  return deleted
end

--- Prunes once, a few seconds after startup.
---@param dir string
function M.setup(dir)
  vim.defer_fn(function()
    M.prune(dir)
  end, 5000)
end

return M
