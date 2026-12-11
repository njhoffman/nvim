-- SKELETIONS (TEMPLATES)
-- filetype -> extension
-- stylua: ignore
local skeletons = {
  python      = 'py',
  applescript = 'applescript',
  -- javascript  = 'jxa',
  make        = 'make',
  -- bash        = 'sh',
  -- sh          = 'sh',
  -- zsh         = 'zsh',
}

-- The text of the skeleton for a filetype, or nil when it can't be read.
local skeleton_lines = function(filetype)
  local path = vim.fn.stdpath("config") .. "/templates/skeleton." .. skeletons[filetype]
  local file = io.open(path, "r")
  if not file then
    vim.notify("Skeleton file not found: " .. path, vim.log.levels.ERROR)
    return
  end
  local lines = vim.split(file:read("*a"), "\n")
  file:close()
  return lines
end

-- Only a named local file with nothing in it: unnamed buffers and remote files (scp://) may be about to get text.
local wants_skeleton = function(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
    return false
  end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" or name:find("://", 1, true) or not vim.bo[buf].modifiable then
    return false
  end
  return vim.deep_equal(vim.api.nvim_buf_get_lines(buf, 0, -1, false), { "" })
end

local load_skeleton = function(ctx)
  vim.defer_fn(function()
    if not wants_skeleton(ctx.buf) then
      return
    end
    local lines = skeleton_lines(ctx.match)
    if not lines then
      return
    end
    vim.api.nvim_buf_set_lines(ctx.buf, 0, -1, false, lines)
    if vim.api.nvim_get_current_buf() == ctx.buf then
      vim.api.nvim_win_set_cursor(0, { #lines, 0 })
    end
  end, 1)
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = vim.tbl_keys(skeletons),
  group = vim.api.nvim_create_augroup("templates", { clear = true }),
  callback = load_skeleton,
})
