-- Runs the current file with the handler for its filetype.

local handlers = {
  lua = function()
    vim.cmd("luafile %")
  end,
  vim = function()
    vim.cmd("source %")
  end,
}

local run_file_handler = function()
  local handler = handlers[vim.bo.filetype]
  if not handler then
    local ft = vim.bo.filetype ~= "" and vim.bo.filetype or "this file type"
    vim.notify("RunFile: no handler for " .. ft, vim.log.levels.WARN)
    return
  end
  handler()
end

return run_file_handler
