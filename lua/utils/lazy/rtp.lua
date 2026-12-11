-- Makes lazy.nvim's add_to_rtp cheap. The original asks Neovim for every runtime directory each time
-- a plugin loads, and that checks all of them on disk: with 200 plugins, a tenth of the startup.
-- This one keeps the list between calls, and asks again only when something else changed the
-- runtimepath in the meantime.
local M = {}

--- Replace add_to_rtp in lazy.nvim's loader module. Does nothing if the function is not there.
--- @param loader table the lazy.core.loader module
function M.patch(loader)
  if type(loader) ~= "table" or type(loader.add_to_rtp) ~= "function" then
    return
  end

  local dirs = {} --- @type string[]
  local option --- @type string? 'runtimepath' as this function last left it

  loader.add_to_rtp = function(plugin)
    if vim.go.runtimepath ~= option then
      dirs = vim.api.nvim_get_runtime_file("", true)
    end

    -- same order as the original: the plugin goes after lazy.nvim's own entry (or before the first
    -- after/ directory), its after/ directory goes after the first after/ directory
    local me = require("lazy.core.config").me
    local idx_dir, idx_after
    for i, path in ipairs(dirs) do
      if path == me then
        idx_dir = i + 1
      elseif path:sub(-6) == "/after" then
        idx_after = i + 1 -- +1 for the plugin directory inserted before it
        idx_dir = idx_dir or i
        break
      end
    end

    table.insert(dirs, idx_dir or (#dirs + 1), plugin.dir)
    local after = plugin.dir .. "/after"
    if vim.uv.fs_stat(after) then
      table.insert(dirs, idx_after or (#dirs + 1), after)
    end

    vim.opt.runtimepath = dirs
    option = vim.go.runtimepath
  end
end

--- Patch the loader when lazy.nvim first requires it. Requiring it from here would be too early:
--- lazy.nvim first puts vim.loader in place of its own module cache.
--- @param lazypath string lazy.nvim's directory
function M.setup(lazypath)
  local name = "lazy.core.loader"
  local path = lazypath .. "/lua/lazy/core/loader.lua"
  if package.loaded[name] or vim.fn.has("win32") == 1 or not vim.uv.fs_stat(path) then
    return
  end
  package.preload[name] = function()
    package.preload[name] = nil
    local loader = assert(loadfile(path))(name)
    M.patch(loader)
    return loader
  end
end

return M
