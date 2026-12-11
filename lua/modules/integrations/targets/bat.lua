-- bat theme. Save it in ~/.config/bat/themes, then run `bat cache --build`.

return {
  filetype = "xml",
  filename = function(theme)
    return theme .. ".tmTheme"
  end,
  generate = function(theme)
    return vim.split(require("core.commands.colorscheme_export").generate_tmtheme(theme), "\n")
  end,
}
