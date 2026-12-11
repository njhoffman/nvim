-- Keeps lazy.nvim's help tags step from failing (E151) on plugins whose doc/ has no help files.
local M = {}

--- Whether :helptags would find something in dir: *.txt, or a translation such as *.frx.
--- @param dir string
--- @return boolean
function M.has_help_files(dir)
  for name, type in vim.fs.dir(dir, { depth = math.huge, follow = true }) do
    name = name:lower()
    if type ~= "directory" and (name:match("%.txt$") or name:match("%.%a%ax$")) then
      return true
    end
  end
  return false
end

--- Skip lazy.nvim's docs task for a doc/ without help files. Does nothing if the task is not where
--- it is expected, so the step then runs as lazy.nvim ships it.
--- @param tasks table the lazy.manage.task.plugin module
function M.patch(tasks)
  local docs = type(tasks) == "table" and tasks.docs
  if type(docs) ~= "table" or type(docs.run) ~= "function" or docs.checks_help_files then
    return
  end
  local run = docs.run
  docs.checks_help_files = true
  docs.run = function(task, ...)
    local dir = vim.tbl_get(task, "plugin", "dir")
    if dir and vim.uv.fs_stat(dir .. "/doc") and not M.has_help_files(dir .. "/doc") then
      return
    end
    return run(task, ...)
  end
end

--- Patch before lazy.nvim's first operation rather than at startup, where loading its task modules
--- would cost time.
function M.setup()
  vim.api.nvim_create_autocmd("User", {
    group = vim.api.nvim_create_augroup("LazyHelptags", { clear = true }),
    pattern = "Lazy*Pre",
    callback = function()
      local ok, tasks = pcall(require, "lazy.manage.task.plugin")
      if ok then
        M.patch(tasks)
      end
    end,
  })
end

return M
