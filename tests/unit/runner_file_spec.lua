describe(":RunFile", function()
  local run = require("modules.runner.handlers.file")
  local path

  before_each(function()
    path = vim.fn.tempname() .. ".lua"
    vim.fn.writefile({ "vim.g.run_file_spec = 'ran'" }, path)
    vim.g.run_file_spec = nil
    vim.cmd("edit! " .. path)
  end)

  after_each(function()
    vim.cmd("bwipeout!")
    vim.fn.delete(path)
  end)

  it("runs a Lua file", function()
    vim.bo.filetype = "lua"
    run()
    assert.are.equal("ran", vim.g.run_file_spec)
  end)

  it("says so when there is no handler", function()
    local notify, message = vim.notify, nil
    vim.notify = function(msg)
      message = msg
    end
    vim.bo.filetype = "cobol"
    run()
    vim.notify = notify
    assert.are.equal("RunFile: no handler for cobol", message)
    assert.is_nil(vim.g.run_file_spec)
  end)
end)
