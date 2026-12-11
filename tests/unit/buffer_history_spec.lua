describe("core.commands.buffer", function()
  local history = require("core.commands.buffer")
  local state = require("core.commands.buffer.state")
  local bufs, notify

  before_each(function()
    notify = vim.notify
    vim.notify = function() end
    vim.cmd("silent! %bwipeout!")
    state.histories = {}
    bufs = {}
    for i = 1, 3 do
      bufs[i] = vim.api.nvim_create_buf(true, false)
      vim.api.nvim_buf_set_name(bufs[i], vim.fn.tempname())
      vim.api.nvim_set_current_buf(bufs[i])
      vim.bo.filetype = "text"
      history.push()
    end
  end)

  after_each(function()
    vim.notify = notify
  end)

  it("skips a deleted buffer going back and forward", function()
    vim.api.nvim_buf_delete(bufs[2], { force = true })
    history.back()
    assert.are.equal(bufs[1], vim.api.nvim_get_current_buf())
    history.forward()
    assert.are.equal(bufs[3], vim.api.nvim_get_current_buf())
  end)

  it("stays put in a window without history", function()
    state.histories = {}
    assert.has_no.errors(history.back)
    assert.has_no.errors(history.forward)
  end)

  it("opens no popup when every buffer is gone", function()
    vim.cmd("silent! %bwipeout!")
    assert.is_false(history.open_popup())
  end)
end)
