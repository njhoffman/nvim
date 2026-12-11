local default_cfg = {
  panel = {
    enabled = true,
    auto_refresh = false,
    keymap = {
      jump_prev = "[[",
      jump_next = "]]",
      accept = "<CR>",
      refresh = "gr",
      open = "<M-CR>",
    },
    layout = {
      position = "bottom", -- | top | left | right | horizontal | vertical
      ratio = 0.4,
    },
  },
  suggestion = {
    enabled = true,
    auto_trigger = false,
    hide_during_completion = true,
    debounce = 75,
    keymap = {
      accept = "<M-l>",
      accept_word = false,
      accept_line = false,
      next = "<M-]>",
      prev = "<M-[>",
      dismiss = "<C-]>",
    },
  },
  filetypes = {
    yaml = false,
    markdown = false,
    help = false,
    gitcommit = false,
    gitrebase = false,
    hgcommit = false,
    svn = false,
    cvs = false,
    ["."] = false,
  },
  logger = {
    file = vim.fn.stdpath("log") .. "/copilot-lua.log",
    file_log_level = vim.log.levels.OFF,
    print_log_level = vim.log.levels.WARN,
    trace_lsp = "off", -- "off" | "messages" | "verbose"
    trace_lsp_progress = false,
    log_lsp_messages = false,
  },
  copilot_node_command = "node", -- Node.js version must be > 18.x
  workspace_folders = {},
  copilot_model = "", -- Current LSP default is gpt-35-turbo, supports gpt-4o-copilot
  root_dir = function()
    return vim.fs.dirname(vim.fs.find(".git", { upward = true })[1])
  end,
  should_attach = nil, -- type is fun(bufnr: integer, bufname: string): boolean
}

require("copilot").setup({
  -- copilot.lua skips yaml and markdown unless they are turned on here
  filetypes = {
    yaml = true,
    markdown = true,
    help = false,
    gitcommit = false,
    gitrebase = false,
    hgcommit = false,
    svn = false,
    cvs = false,
    TelescopePrompt = false,
    ["dap-repl"] = false,
    ["."] = false,
  },
  server_opts_overrides = {
    -- trace = 'verbose',
    settings = {
      advanced = {
        listCount = 5, -- #completions for panel
        inlineSuggestCount = 5, -- #completions for getCompletions
      },
    },
  },
  suggestion = {
    enabled = true,
    auto_trigger = true,
    debounce = 120,
    trigger_on_accept = false,
    suggestion_notification = function()
      vim.cmd.redrawstatus()
    end,
    -- mapped below
    keymap = {
      accept = false,
      accept_word = false,
      accept_line = false,
      next = false,
      prev = false,
      dismiss = false,
      toggle_auto_trigger = false,
    },
  },
  -- copilot_node_command = { "nvm", "exec", "default", "node" },
  panel = {
    enabled = false,
    auto_refresh = true,
    keymap = {
      jump_prev = "[[",
      jump_next = "]]",
      accept = "<CR>",
      open = "<M-CR>",
      -- refresh = 'gr',
      refresh = false,
    },
    layout = {
      position = "bottom", -- | top | left | right
      ratio = 0.3,
    },
  },
  root_dir = function()
    return vim.fs.dirname(vim.fs.find(".git", { upward = true })[1])
  end,
  workspace_folders = { "/home/nicholas/.config/nvim" },
  -- copilot_model = "gpt-4o-copilot", -- Current LSP default is gpt-35-turbo, supports gpt-4o-copilot
})

-- keeps the statusline label current
require("copilot.status").register_status_notification_handler(vim.schedule_wrap(function()
  vim.cmd.redrawstatus()
end))

local suggestion = require("copilot.suggestion")
local map = require("lib.mapper").map

map("i", "<C-t>", suggestion.accept, { desc = "copilot accept suggestion" })
map("i", '<M-">', suggestion.accept, { desc = "copilot accept suggestion" })
map("i", "<M-'>", suggestion.accept_word, { desc = "copilot accept word" })

-- <Tab> accepts the line: see configs/nvim-cmp/keys-main.lua

-- C-S-j and M-n
map("i", "<M-NL>", suggestion.next, { desc = "copilot next suggestion" })
map("i", "<M-n>", suggestion.next, { desc = "copilot next suggestion" })
map("i", "<M-S-k>", suggestion.prev, { desc = "copilot prev suggestion" })
map("i", "<M-P>", suggestion.prev, { desc = "copilot prev suggestion" })

map("i", "<M-c>", suggestion.dismiss, { desc = "copilot clear suggestion" })
map("i", "<C-c>", suggestion.dismiss, { desc = "copilot clear suggestion" })
