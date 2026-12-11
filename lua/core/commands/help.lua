-- Help commands: help tags, and creating and exporting files from doc/helpfiles.

local function get_help_cursor()
  require("configs.telescope.launcher")("builtin", "help_tags")
end

local cfg = {
  dir_src = vim.fn.stdpath("config") .. "/doc/helpfiles",
  dir_dest = vim.fn.stdpath("data") .. "/site/doc",
  template_src = vim.fn.stdpath("config") .. "/doc/helpfiles/_template.txt",
  template_dest = vim.fn.stdpath("config") .. "/doc/helpfiles/template.txt",
}

local edit_new_helpfile = function()
  if vim.fn.filereadable(cfg.template_src) == 0 then
    vim.notify("File not found: " .. cfg.template_src)
    return
  end
  -- todo: check for existing
  vim.cmd("!cp -n " .. cfg.template_src .. " " .. cfg.template_dest)
  vim.cmd("e " .. cfg.template_dest)
end

local export_help_files = function()
  vim.fn.mkdir(cfg.dir_dest, "p")

  local n = 0
  for _, file in ipairs(vim.fn.glob(cfg.dir_src .. "/*", nil, true)) do
    local name = vim.fs.basename(file)
    if name ~= "_template.txt" then
      local ok, err = vim.uv.fs_copyfile(file, cfg.dir_dest .. "/" .. name)
      if ok then
        n = n + 1
      else
        vim.notify("Could not export " .. name .. ": " .. err, vim.log.levels.ERROR)
      end
    end
  end
  -- a duplicate tag is an error, after the tags file is written
  local ok, err = pcall(vim.cmd.helptags, vim.fn.fnameescape(cfg.dir_dest))
  if not ok then
    vim.notify(err, vim.log.levels.WARN)
  end
  vim.notify("Exported " .. n .. " help files to " .. cfg.dir_dest)
end

return {
  edit_new_helpfile = edit_new_helpfile,
  export_help_files = export_help_files,
  get_help_cursor = get_help_cursor,
}
