local defaults = require("feline.default_components").statusline.icons
-- local provider_neocomposer = require('configs.feline.provider-neocomposer')
local custom_status_comps = require("configs.feline.components")
local colors = require("configs.feline.colors")

-- o[a]  N?: dap

local custom_providers = {
  -- lsp_code_actions = require('configs.feline.provider-lsp-code-actions').provider,
  -- lsp_references = require('configs.feline.provider-lsp-references').provider,
  project = require("configs.feline.provider-project").provider,
  neocomposer = require("configs.feline.provider-neocomposer").provider,
  ascii = require("configs.feline.provider-ascii").provider,
  line_count = require("configs.feline.provider-line_count").provider,
  misc_stats = require("configs.feline.provider-misc-stats").provider,
}

local conditions = {
  diagnostic_enable = function(fn, type)
    return function()
      local diagnostics_count = fn()[type]
      return diagnostics_count and diagnostics_count ~= 0
    end
  end,
  buffer_not_empty = function()
    return vim.fn.empty(vim.fn.expand("%:t")) ~= 1
  end,
  check_git_workspace = function()
    local filepath = vim.fn.expand("%:p:h")
    local gitdir = vim.fn.finddir(".git", filepath .. ";")
    return gitdir and #gitdir > 0 and #gitdir < #filepath
  end,
}

local status_comps = vim.deepcopy(defaults)
table.insert(status_comps.active[1], 3, custom_status_comps.ProjectComponent)
status_comps.active[1][4].left_sep = {
  hl = {
    -- bg = require('feline.providers.vi_mode').get_mode_color(),
    bg = "oceanblue",
  },
  str = " ",
}

-- { provider = 'diagnostic_errors', hl = { fg = 'red' } },
-- { provider = 'diagnostic_warnings', hl = { fg = 'yellow' } },
-- { provider = 'diagnostic_hints', hl = { fg = 'cyan' } }
-- { provider = 'diagnostic_info', hl = { fg = 'skyblue' } },
table.insert(status_comps.active[1], 7, custom_status_comps.AsciiComponent)
table.insert(status_comps.active[1], 8, custom_status_comps.LineCountComponent)
status_comps.active[2][1] = custom_status_comps.MiscStats
status_comps.active[2][2] = custom_status_comps.FiletypeComponent
status_comps.active[2][3] = custom_status_comps.NoiceComponent
status_comps.active[2][4] = custom_status_comps.GitBranchComponent
status_comps.active[2][5] = custom_status_comps.GitDiffAddedComponent
status_comps.active[2][6] = custom_status_comps.GitDiffChangedComponent
status_comps.active[2][7] = custom_status_comps.GitDiffRemovedComponent
status_comps.active[2][8] = custom_status_comps.SearchCountComponent
status_comps.active[2][9] = custom_status_comps.LinePercentageComponent
status_comps.active[2][10] = custom_status_comps.ScrollBarComponent

local statusline_cfg = {
  components = status_comps,
  colors = { bg = colors.main.bg, fg = colors.main.fg },
  vi_mode_colors = colors.vi_mode,
  separators = {
    vertical_bar = "┃",
    vertical_bar_thin = "│",
    left = "",
    right = "",
    block = "█",
    left_filled = "",
    right_filled = "",
    slant_left = "",
    slant_left_thin = " ",
    slant_right = "",
    slant_right_thin = " ",
    slant_left_2 = "",
    slant_left_2_thin = " ",
    slant_right_2 = "",
    slant_right_2_thin = " ",
    left_rounded = "",
    left_rounded_thin = "",
    right_rounded = "",
    right_rounded_thin = "",
    circle = "●",
  },
  force_inactive = {
    filetypes = {
      "^NvimTree$",
      "^fugitive$",
      "^fugitiveblame$",
      "^help$",
      "^neo-tree",
      "^packer$",
      "^qf$",
      "^query",
      "^spectre_panel",
      "^startify$",
      "^Telescope",
      "^tablegen$",
      "^tsplayground$",
    },
    buftypes = {
      "^nofile$",
      "^terminal$",
    },
    bufnames = {},
  },
  custom_providers = custom_providers,
}
require("feline").setup(statusline_cfg)

vim.api.nvim_create_user_command("FelineRestart", function()
  require("feline").setup(statusline_cfg)
end, { desc = "Restart feline status line" })
