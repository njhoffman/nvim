-- fzf colors, one --color option per line as in an FZF_DEFAULT_OPTS_FILE

local color = require("modules.integrations.highlights").color

-- fzf color name, highlight groups to try in order, attribute
local map = {
  { "fg", { "TelescopeNormal", "NormalFloat", "Normal" }, "fg" },
  { "bg", { "TelescopeNormal", "NormalFloat", "Normal" }, "bg" },
  { "hl", { "TelescopeMatching", "Search" }, "fg" },
  { "fg+", { "TelescopeSelection", "PmenuSel", "Normal" }, "fg" },
  { "bg+", { "TelescopeSelection", "PmenuSel", "CursorLine" }, "bg" },
  { "hl+", { "TelescopeMatching", "IncSearch" }, "fg" },
  { "border", { "TelescopeBorder", "FloatBorder" }, "fg" },
  { "label", { "TelescopeTitle", "FloatTitle", "Title" }, "fg" },
  { "prompt", { "TelescopePromptPrefix", "Question" }, "fg" },
  { "query", { "TelescopePromptNormal", "Normal" }, "fg" },
  { "pointer", { "TelescopeSelectionCaret", "Special" }, "fg" },
  { "marker", { "TelescopeMultiSelection", "String" }, "fg" },
  { "info", { "TelescopePromptCounter", "Comment" }, "fg" },
  { "spinner", { "Special" }, "fg" },
  { "header", { "Comment" }, "fg" },
}

return {
  filetype = "conf",
  filename = function(theme)
    return theme .. ".fzfrc"
  end,
  generate = function(theme)
    local lines = { "# fzf colors from the Neovim colorscheme " .. theme }
    for _, item in ipairs(map) do
      local name, groups, attr = unpack(item)
      -- -1 is the terminal's own background
      local value = color(groups, attr) or (name:match("^bg") and "-1")
      if value then
        table.insert(lines, ("--color=%s:%s"):format(name, value))
      end
    end
    return lines
  end,
}
