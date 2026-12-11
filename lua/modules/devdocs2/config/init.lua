-- Merges DevDocs options and holds the data paths and float window options.

local M = {}

local path = require("plenary.path")
local defaults = require("modules.devdocs2.config.defaults")

---@class nvim_devdocs.Config
M.options = {}

-- plenary paths, filled in by setup
M.paths = {}

M.setup = function(new_config)
  M.options = vim.tbl_deep_extend("force", defaults, new_config or {})

  local dir = path:new(M.options.dir_path)
  M.paths = {
    data_dir = dir,
    docs_dir = dir:joinpath("docs"),
    index = dir:joinpath("index.json"),
    lock = dir:joinpath("docs-lock.json"),
    registry = dir:joinpath("registry.json"),
  }

  return defaults
end

M.get_float_options = function()
  local ui = vim.api.nvim_list_uis()[1]
  local row = (ui.height - M.options.float_win.height) * 0.5
  local col = (ui.width - M.options.float_win.width) * 0.5
  local float_opts = M.options.float_win

  float_opts.row = M.options.float_win.row or row
  float_opts.col = M.options.float_win.col or col
  float_opts.zindex = 10

  return float_opts
end

return M
