-- Debugs the current Lua file in a Neovim of its own (<leader>dl). one-small-step-for-vimkind once
-- had this as run_this().

local M = {}

local job

local stop = function()
  if job then
    pcall(vim.fn.jobstop, job)
    job = nil
  end
end

-- Runs in the other Neovim once the debugger is attached.
local run_file = [[
  local path = ...
  local ok, err = pcall(vim.cmd.luafile, vim.fn.fnameescape(path))
  if not ok then
    print(err)
  end
  require("osv").stop()
]]

M.run_this = function()
  local path = vim.api.nvim_buf_get_name(0)
  if vim.bo.filetype ~= "lua" or vim.fn.filereadable(path) == 0 then
    vim.notify("Not a Lua file on disk", vim.log.levels.WARN)
    return
  end
  if vim.bo.modified then
    vim.cmd("silent update")
  end

  local dap = require("dap")
  stop()
  job = vim.fn.jobstart({ vim.v.progpath, "--embed", "--headless", "-n", "-i", "NONE" }, {
    rpc = true,
    cwd = vim.fn.getcwd(),
  })
  local ok, server =
    pcall(vim.rpcrequest, job, "nvim_exec_lua", [[return require("osv").launch({})]], {})
  if not ok or type(server) ~= "table" then
    stop()
    vim.notify("Cannot start the Lua debugger: " .. vim.inspect(server), vim.log.levels.ERROR)
    return
  end

  local started = job
  dap.listeners.after.configurationDone.debug_lua = function()
    dap.listeners.after.configurationDone.debug_lua = nil
    vim.rpcnotify(started, "nvim_exec_lua", run_file, { path })
  end
  for _, event in ipairs({ "event_terminated", "event_exited", "disconnect" }) do
    dap.listeners.after[event].debug_lua = stop
  end
  dap.run({
    type = "nlua",
    request = "attach",
    name = "Debug " .. vim.fs.basename(path),
    host = server.host,
    port = server.port,
  })
end

return M
