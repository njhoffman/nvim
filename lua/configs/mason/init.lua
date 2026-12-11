-- https://raw.githubusercontent.com/williamboman/mason.nvim/main/README.md
-- https://raw.githubusercontent.com/williamboman/mason-lspconfig.nvim/main/README.md

local tool_packages = require("configs.mason.tools")
local tool_settings = { ensure_installed = tool_packages }

local mason_settings = {
  ui = {
    border = "rounded",
    icons = {
      package_installed = "✓",
      package_pending = "➜",
      package_uninstalled = "✗",
    },
    keymaps = {
      -- Keymap to apply language filter
      apply_language_filter = "<leader>ff",
    },
  },
}

-- mason-lspconfig is set up in core.lsp.servers: its setup enables servers, which needs nvim-lspconfig loaded.
require("mason").setup(mason_settings)
require("modules.mason_pins").setup()
require("mason-tool-installer").setup(tool_settings)
