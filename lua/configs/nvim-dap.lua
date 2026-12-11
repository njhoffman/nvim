-- Debug adapters and what to debug. Keys and the debug view: lua/plugins/dap.lua

local dap = require("dap")

-- Lua: a Neovim that one-small-step-for-vimkind listens in (<leader>dL there, or <leader>dl here)
dap.adapters.nlua = function(callback, config)
  callback({ type = "server", host = config.host or "127.0.0.1", port = config.port or 8086 })
end

dap.configurations.lua = {
  {
    type = "nlua",
    request = "attach",
    name = "Attach to the Neovim that ran <leader>dL",
  },
}

-- Python: debugpy, installed by Mason (lua/configs/mason/tools.lua)
dap.adapters.python = function(callback, config)
  if config.request == "attach" then
    local connect = config.connect or {}
    callback({ type = "server", host = connect.host or "127.0.0.1", port = connect.port or 5678 })
    return
  end
  callback({
    type = "executable",
    command = vim.fn.stdpath("data") .. "/mason/bin/debugpy-adapter",
    options = { source_filetype = "python" },
  })
end

-- The project's own Python: an active virtual environment, one in a parent directory, or the system's
local python = function()
  local venvs = { vim.env.VIRTUAL_ENV }
  local found = vim.fs.find({ ".venv", "venv" }, {
    upward = true,
    type = "directory",
    limit = math.huge,
    path = vim.fs.dirname(vim.api.nvim_buf_get_name(0)),
  })
  for _, venv in ipairs(vim.list_extend(venvs, found)) do
    if vim.fn.executable(venv .. "/bin/python") == 1 then
      return venv .. "/bin/python"
    end
  end
  return vim.fn.exepath("python3")
end

dap.configurations.python = {
  {
    type = "python",
    request = "launch",
    name = "Run this file",
    program = "${file}",
    cwd = "${workspaceFolder}",
    console = "integratedTerminal",
    pythonPath = python,
  },
  {
    type = "python",
    request = "launch",
    name = "Run this file with arguments",
    program = "${file}",
    args = function()
      return vim.split(vim.fn.input("Arguments: "), " +", { trimempty = true })
    end,
    cwd = "${workspaceFolder}",
    console = "integratedTerminal",
    pythonPath = python,
  },
  {
    type = "python",
    request = "launch",
    name = "Run pytest on this file",
    module = "pytest",
    args = { "${file}" },
    cwd = "${workspaceFolder}",
    console = "integratedTerminal",
    pythonPath = python,
  },
  {
    type = "python",
    request = "attach",
    name = "Attach to debugpy on port 5678",
    connect = { host = "127.0.0.1", port = 5678 },
  },
}

-- The view opens with a session and stays open after it, to read the output
for _, request in ipairs({ "launch", "attach" }) do
  dap.listeners.before[request].dap_view = function()
    require("dap-view").open()
  end
end

pcall(require, "nvim-dap-virtual-text")
