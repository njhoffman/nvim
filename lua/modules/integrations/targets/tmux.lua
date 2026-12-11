-- tmux style options, to source from tmux.conf

local color = require("modules.integrations.highlights").color

-- tmux option, highlight groups to try in order for fg and bg
local map = {
  { "status-style", { "StatusLine", "Normal" }, { "StatusLine" } },
  { "pane-border-style", { "WinSeparator", "LineNr" }, {} },
  { "pane-active-border-style", { "FloatBorder", "Title" }, {} },
  { "message-style", { "MoreMsg", "Normal" }, { "NormalFloat" } },
  { "mode-style", { "Visual", "Normal" }, { "Visual" } },
  { "copy-mode-match-style", { "Search" }, { "Search" } },
  { "copy-mode-current-match-style", { "CurSearch", "IncSearch" }, { "CurSearch" } },
  { "menu-style", { "Pmenu", "Normal" }, { "Pmenu" } },
  { "menu-selected-style", { "PmenuSel", "Normal" }, { "PmenuSel" } },
  { "menu-border-style", { "FloatBorder" }, {} },
}

return {
  filetype = "tmux",
  filename = function(theme)
    return theme .. ".tmux.conf"
  end,
  generate = function(theme)
    local lines = { "# tmux styles from the Neovim colorscheme " .. theme }
    for _, item in ipairs(map) do
      local option, fg_groups, bg_groups = unpack(item)
      local fg, bg = color(fg_groups, "fg"), color(bg_groups, "bg")
      if fg or bg then
        local style = ("fg=%s,bg=%s"):format(fg or "default", bg or "default")
        table.insert(lines, ("set -g %s '%s'"):format(option, style))
      end
    end
    return lines
  end,
}
