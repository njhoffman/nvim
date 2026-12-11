-- PSL (Percent Substitution Language) highlights for html and spidercode.
-- matchadd() belongs to the window, so the matches follow the buffer shown in it.

local M = {}

local filetypes = { html = true, spidercode = true }

local groups = {
  pslMultiline = "#b48ead",
  pslDirective = "#b48ead",
  pslNegative = "#bf616a",
  pslPositive = "#a3be8c",
  pslImport = "#81a1c1",
  pslVariable = "#ebcb8b",
}

-- Higher priority wins; pslVariable is lowest so the specific patterns show
local matches = {
  { "pslVariable", [[%\(MULTILINE\|spidercode\)\@![a-zA-Z_][a-zA-Z0-9_]*%]], 10 },
  { "pslNegative", [[%![^!]\+!%]], 11 },
  { "pslPositive", [[%?[^?]\+?%]], 11 },
  -- The opening %import and the closing %, so variables between them keep pslVariable
  { "pslImport", [[%import ]], 11 },
  { "pslImport", [[\.\w\+\zs%\ze\($\|%\|<\)]], 11 },
  { "pslMultiline", [[^%MULTILINE%$]], 12 },
  { "pslDirective", [[^%spidercode%$]], 12 },
}

--- Add the matches to the current window, or remove them, to suit its buffer.
function M.sync()
  local wanted = filetypes[vim.bo.filetype] == true
  local ids = vim.w.psl_matches
  if wanted and not ids then
    vim.w.psl_matches = vim.tbl_map(function(match)
      return vim.fn.matchadd(unpack(match))
    end, matches)
  elseif ids and not wanted then
    for _, id in ipairs(ids) do
      pcall(vim.fn.matchdelete, id)
    end
    vim.w.psl_matches = nil
  end
end

--- Start following windows. Safe to call on every FileType event.
function M.attach()
  for group, fg in pairs(groups) do
    vim.api.nvim_set_hl(0, group, { fg = fg, default = true })
  end
  vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "FileType" }, {
    group = vim.api.nvim_create_augroup("psl_matches", { clear = true }),
    callback = M.sync,
  })
  M.sync()
end

return M
