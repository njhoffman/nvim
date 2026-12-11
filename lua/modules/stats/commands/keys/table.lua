-- :Stats keys table: keymaps as tables, by source and status.

local output = require("modules.stats.output")

local all = function(view, stats)
  view = view or "logfile"
  local lines = {}
  local p = function(line)
    table.insert(lines, line)
  end

  p("             total normal visual insert operator command select term vis_sel")
  p("-----------------------------------------------------------------------------")

  local function gen_row(name, keymap)
    p(
      (name .. " %4d   %4d   %4d   %4d    %4d   %4d   %4d   %4d   %4d"):format(
        keymap.total,
        keymap.normal,
        keymap.visual,
        keymap.insert,
        keymap.operator,
        keymap.command,
        keymap.select,
        keymap.terminal,
        keymap.vis_select
      )
    )
  end

  local s = stats
  gen_row("neovim      ", s.neovim)
  gen_row("mapper      ", s.mapper)
  if s.whichkey.ok then
    gen_row("wk ok       ", s.whichkey.ok)
    gen_row("wk todo     ", s.whichkey.todo)
    gen_row("wk dupes    ", s.whichkey.duplicates)
    gen_row("wk conflicts", s.whichkey.conflicts)
  end
  output[view](lines, "Keys Table")
end

-- The table has one row per source, so a source name changes nothing
local stats = function(args, stats)
  local view = args[4] or args[3]
  all(output[view] and view or nil, stats)
end

return { stats = stats }
