-- Keymaps for launching terminal tools through WezTerm.

local map = vim.keymap.set
local wez = require("core.commands.termints.wezterm-cli")

map("n", "<leader>ls", function()
  wez.spawn({
    "/usr/bin/zsh",
    "-c",
    "ls -lash; read -sk",
  })
end)

require("core.commands.termints.git")
require("core.commands.termints.repl")
