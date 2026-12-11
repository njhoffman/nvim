describe("codecompanion share", function()
  it("adds each file once", function()
    local added, notify = {}, vim.notify
    vim.notify = function() end
    package.loaded["codecompanion"] = {
      last_chat = function()
        return {
          context_items = { { path = "/x/old" } },
          context = {
            add = function(_, item)
              table.insert(added, item.path)
            end,
          },
        }
      end,
    }
    local count = require("configs.codecompanion.utils.share").share({ "/x/old", "/x/new" })
    package.loaded["codecompanion"] = nil
    vim.notify = notify
    assert.are.equal(1, count)
    assert.are.same({ "/x/new" }, added)
  end)
end)

describe("trash_file", function()
  local dir, path

  before_each(function()
    path = vim.env.PATH
    dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    vim.env.PATH = dir .. ":" .. path
    vim.cmd.edit(dir .. "/file.txt")
    vim.cmd("silent write")
  end)

  after_each(function()
    vim.env.PATH = path
    vim.cmd("silent! %bwipeout!")
  end)

  local function trash_put(code)
    vim.fn.writefile({ "#!/bin/sh", "exit " .. code }, dir .. "/trash-put")
    vim.fn.setfperm(dir .. "/trash-put", "rwxr-xr-x")
    local message
    local notify = vim.notify
    vim.notify = function(msg)
      message = msg
    end
    local buf = vim.api.nvim_get_current_buf()
    require("core.commands.system").trash_file()
    vim.wait(2000, function()
      return message ~= nil
    end)
    vim.notify = notify
    return buf, message
  end

  it("keeps the buffer when trashing fails", function()
    local buf, message = trash_put(1)
    assert.is_true(vim.api.nvim_buf_is_valid(buf))
    assert.is_truthy(message:find("Could not trash", 1, true))
  end)

  it("closes the buffer when it succeeds", function()
    local buf, message = trash_put(0)
    assert.is_false(vim.api.nvim_buf_is_valid(buf))
    assert.is_truthy(message:find("sent to trash", 1, true))
  end)
end)

describe("undo entries", function()
  it("restores the text when a diff fails", function()
    vim.cmd.enew()
    for _, text in ipairs({ "one", "two", "three" }) do
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { text })
      vim.cmd("let &ul=&ul")
    end
    local diff = vim.diff
    vim.diff = function()
      error("boom")
    end
    local ok = pcall(require("modules.undo.generate"), {})
    vim.diff = diff
    assert.is_false(ok)
    assert.are.same({ "three" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)
end)

describe(":TailStop", function()
  it("stops the timer", function()
    local state = require("modules.tail.state")
    state.timer_id = vim.fn.timer_start(60000, function() end)
    local id = state.timer_id
    require("modules.tail.commands").stop_tail()
    assert.are.same({}, vim.fn.timer_info(id))
    assert.is_nil(state.timer_id)
  end)
end)

describe("quickfix text", function()
  it("shows no file for entries without one", function()
    vim.cmd.edit(vim.fn.tempname() .. "_current.lua")
    vim.fn.setqflist({ { text = "make: error" } })
    local id = vim.fn.getqflist({ id = 0 }).id
    local lines =
      require("modules.components.quickfix").qf_text({ id = id, start_idx = 1, end_idx = 1 })
    assert.is_nil(lines[1]:find("_current", 1, true))
    assert.is_truthy(lines[1]:find("make: error", 1, true))
  end)
end)

describe("beacon", function()
  it("stops when its buffer lost the line", function()
    local beacon = require("modules.components.beacon")
    vim.cmd.enew()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "a", "b", "c d e f" })
    vim.api.nvim_win_set_cursor(0, { 3, 2 })
    vim.v.errmsg = ""
    local instance = beacon.new(nil, { from = "#ffffff", to = "#000000", steps = 10, interval = 5 })
    instance:start()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "a" })
    vim.wait(200)
    assert.is_false(instance.timer:is_active())
    assert.are.equal("", vim.v.errmsg)
  end)
end)
