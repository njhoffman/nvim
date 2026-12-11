-- System helpers: yank the file path or cwd, and trash the current file.

local yank_path = function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  local home = vim.fn.getenv("HOME")
  local display_path = path
  if type(home) == "string" and home ~= "" then
    display_path = path:gsub(vim.pesc(home), "~")
  end
  vim.notify("`" .. display_path .. '` yanked to "+"', vim.log.levels.INFO)
end

local yank_cwd = function()
  local project_root
  local ok, project_nvim = pcall(require, "project_nvim")
  if ok and project_nvim.get_project_root then
    project_root = project_nvim.get_project_root()
  end

  -- Fallback to vim.fn.getcwd() if project_nvim not available
  if not project_root or project_root == "" then
    project_root = vim.fn.getcwd()
  end

  vim.fn.setreg("+", project_root)
  vim.notify("`" .. project_root .. '` yanked to "+"', vim.log.levels.INFO)
end

local function trash_file()
  local fname = vim.api.nvim_buf_get_name(0)

  if fname == "" then
    vim.notify("Cannot trash: buffer has no associated file", vim.log.levels.WARN)
    return
  end

  if vim.fn.executable("trash-put") == 0 then
    vim.notify("Cannot trash: trash-put (trash-cli) is not installed", vim.log.levels.ERROR)
    return
  end

  -- Save file first if modified
  if vim.bo.modified then
    vim.cmd.update({ bang = true })
  end

  local basename = vim.fn.expand("%:t")

  local buf = vim.api.nvim_get_current_buf()
  vim.system({ "trash-put", "--", fname }, { text = true }, function(result)
    vim.schedule(function()
      if result.code ~= 0 then
        local reason = vim.trim(result.stderr or "")
        vim.notify("Could not trash " .. fname .. ": " .. reason, vim.log.levels.ERROR)
        return
      end
      if vim.api.nvim_buf_is_valid(buf) then
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
      end
      vim.notify('"' .. basename .. '" sent to trash', vim.log.levels.INFO)
    end)
  end)
end

return {
  trash_file = trash_file,
  yank_path = yank_path,
  yank_cwd = yank_cwd,
}
