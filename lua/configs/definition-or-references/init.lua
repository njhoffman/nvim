---@diagnostic disable-next-line: unused-local
local default_cfg = {
  -- Prints useful logs about what event are triggered, and reasons actions are executed.
  debug = false,
  -- Callback that gets called just before sending first request
  before_start_callback = function() end,
  -- Callback that gets called just after opening entry and settig cursor position
  after_jump_callback = function(_) end,
  -- Callback that gets called with all of the references lsp result. You can do whatever you want
  -- with this data e.g. display it in the `telescope` window
  -- For example see Wiki pages
  on_references_result = nil,
}

-- on first use: this loads Telescope
local telescope_handler = function(...)
  return require("configs.definition-or-references.telescope")(...)
end
local cfg = { on_references_result = telescope_handler, debug = false }
require("definition-or-references").setup(cfg)
require("lib.mapper").map(
  "n",
  "gd",
  require("definition-or-references").definition_or_references,
  { desc = "lsp definition or references" }
)
