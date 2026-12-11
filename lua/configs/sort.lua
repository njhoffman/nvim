local cfg = {
  -- List of delimiters, in descending order of priority, to automatically sort on.
  delimiters = {
    ",",
    "|",
    ";",
    ":",
    "s", -- Space
    "t", -- Tab
  },
  -- its [s and ]s would replace the spelling motions
  mappings = { motion = false },
}
require("sort").setup(cfg)

-- vim.cmd([[
--   nnoremap <silent> go <Cmd>Sort<CR>
--   vnoremap <silent> go <Esc><Cmd>Sort<CR>
--   ]])
