-- IndentGuidesOdd
-- IndentGuidesEven
-- IndentBlanklineChar
-- IndentSpaceChar
-- IndentContextChar
-- IndentContextStart
-- IndentSpaceCharBlankline
-- vim.cmd([[highlight default IndentBlanklineIndent1 guifg=#E06C75 gui=nocombine]])
-- vim.cmd([[highlight default IndentBlanklineIndent2 guifg=#E5C07B gui=nocombine]])
-- vim.cmd([[highlight default IndentBlanklineIndent3 guifg=#98C379 gui=nocombine]])
-- vim.cmd([[highlight default IndentBlanklineIndent4 guifg=#56B6C2 gui=nocombine]])
-- vim.cmd([[highlight default IndentBlanklineIndent5 guifg=#61AFEF gui=nocombine]])
-- vim.cmd([[highlight default IndentBlanklineIndent6 guifg=#C678DD gui=nocombine]])

local ft_exclude = {
  "alpha",
  "dap.*",
  "dashboard",
  "guihua",
  "help",
  "lazy",
  "lspinfo",
  "mason",
  "navbuddy",
  "neo-tree",
  "noice",
  "noice.log",
  "null-ls-info",
  "qf",
  "sidekick",
  "NvimTree",
  "tablegen",
  "Trouble",
}
local bt_exclude = { "terminal", "prompt", "nofile", "quickfix", "markdown" }

vim.g.indent_blankline_show_trailing_blankline_indent = false
vim.g.indent_blankline_use_treesitter = false
require("ibl").setup({
  debounce = 300,
  indent = { char = "│" },
  -- whitespace = { highlight = { 'Whitespace', 'NonText' } },
  scope = { enabled = false },
  exclude = { filetypes = ft_exclude, buftypes = bt_exclude },
})
