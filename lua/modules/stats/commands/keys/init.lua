-- :Stats keys: overview of keymap counts by source.

local output = require("modules.stats.output")
local stats_track = function() end

local keys_overview = function(view, stats)
  view = output[view] and view or "notify"
  local lines = {
    stats.mapper.total .. " mapper",
    stats.neovim.total .. " neovim",
  }
  if stats.whichkey.ok then
    table.insert(lines, stats.whichkey.ok.total .. " whichkey")
  end
  output[view](lines, "Keys Overview")
end

local stats = function(args)
  local records = require("lib.mapper.records")
  local stats = require("lib.mapper.stats").get_stats()
  local cmd_map = {
    dump = require("modules.stats.commands.keys.list").stats,
    tree = require("modules.stats.commands.keys.tree").stats,
    list = require("modules.stats.commands.keys.list").stats,
    table = require("modules.stats.commands.keys.table").stats,
  }

  if cmd_map[args[2]] then
    cmd_map[args[2]](args, stats, records)
  else
    keys_overview(args[2], stats)
  end
end

return {
  stats = stats,
  stats_track = stats_track,
}
