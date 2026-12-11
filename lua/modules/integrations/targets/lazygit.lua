-- lazygit theme, to merge into ~/.config/lazygit/config.yml

local color = require("modules.integrations.highlights").color

-- lazygit name, highlight groups to try in order, attribute, style
local map = {
  { "activeBorderColor", { "TelescopeBorder", "FloatBorder" }, "fg", "bold" },
  { "inactiveBorderColor", { "WinSeparator", "LineNr" }, "fg" },
  { "searchingActiveBorderColor", { "CurSearch", "Search" }, "fg", "bold" },
  { "optionsTextColor", { "Comment" }, "fg" },
  { "selectedLineBgColor", { "Visual", "CursorLine" }, "bg" },
  { "inactiveViewSelectedLineBgColor", { "CursorLine", "Visual" }, "bg" },
  { "cherryPickedCommitFgColor", { "DiffAdd", "String" }, "fg" },
  { "markedBaseCommitFgColor", { "WarningMsg" }, "fg" },
  { "unstagedChangesColor", { "DiffDelete", "Error" }, "fg" },
  { "defaultFgColor", { "Normal" }, "fg" },
}

return {
  filetype = "yaml",
  filename = function(theme)
    return theme .. ".lazygit.yml"
  end,
  generate = function(theme)
    local lines = { "# lazygit colors from the Neovim colorscheme " .. theme, "gui:", "  theme:" }
    for _, item in ipairs(map) do
      local name, groups, attr, style = unpack(item)
      local value = color(groups, attr)
      if value then
        table.insert(lines, ("    %s:"):format(name))
        table.insert(lines, ("      - %q"):format(value))
        if style then
          table.insert(lines, "      - " .. style)
        end
      end
    end
    return lines
  end,
}
