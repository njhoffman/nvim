-- toggle !important (useful for debugging selectors)
vim.keymap.set('n', '<leader>I', function()
  local line = vim.api.nvim_get_current_line()
  if line:find('!important') then
    line = line:gsub(' !important', '')
  else
    line = line:gsub(';?$', ' !important;', 1)
  end
  vim.api.nvim_set_current_line(line)
end, { buffer = true, desc = ' Toggle !important', nowait = true })

--------------------------------------------------------------------------------

-- Project config: ./.nvim.lua, run once per session and only after vim.secure asks to trust it
vim.defer_fn(function()
  local path = (vim.uv.cwd() or '') .. '/.nvim.lua'
  vim.g.css_project_config = vim.g.css_project_config or {}
  if vim.g.css_project_config[path] or not vim.uv.fs_stat(path) then
    return
  end
  vim.g.css_project_config = vim.tbl_extend('force', vim.g.css_project_config, { [path] = true })
  local source = vim.secure.read(path)
  if type(source) ~= 'string' then
    return
  end
  local chunk, err = load(source, '@' .. path)
  if not chunk then
    vim.notify(err, vim.log.levels.ERROR)
    return
  end
  chunk()
end, 200)
