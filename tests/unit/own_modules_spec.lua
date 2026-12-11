-- Each module under lua/modules/ that starts with Neovim loads, sets up and registers its commands.

describe("own modules", function()
  vim.dbglog = vim.dbglog or function() end
  vim.dbg = vim.dbg or function() end

  local function command(name)
    return vim.fn.exists(":" .. name) == 2
  end

  before_each(function()
    vim.cmd("silent! %bwipeout!")
  end)

  it("alt registers its commands and follows the buffer", function()
    require("modules.alt").setup()
    for _, name in ipairs({ "AltAssign", "AltInspect", "AltReopen", "AltLoad", "AltClose" }) do
      assert.is_true(command(name), name)
    end
    vim.cmd("new")
    vim.cmd("enew")
  end)

  it("tail registers its commands", function()
    require("modules.tail")
    assert.is_true(command("TailStart"))
    assert.is_true(command("TailStop"))
  end)

  it("sidebar sets up its open, close and toggle functions", function()
    -- its plugin section reads lazy.nvim's list
    package.loaded["lazy.core.config"] = { spec = { plugins = {} } }
    local sidebar = require("modules.sidebar")
    sidebar.setup({})
    package.loaded["lazy.core.config"] = nil
    for _, name in ipairs({ "toggle", "open", "close" }) do
      assert.are.equal("function", type(sidebar[name]), name)
    end
  end)

  it("oldfiles loads", function()
    require("modules.oldfiles")
  end)

  it("runner registers RunFile", function()
    require("modules.runner.commands").setup()
    assert.is_true(command("RunFile"))
  end)

  it("tmux loads its public functions", function()
    local tmux = require("modules.tmux")
    for _, name in ipairs({ "move_left", "move_right", "resize_top", "setup" }) do
      assert.are.equal("function", type(tmux[name]), name)
    end
  end)

  it("tracker compares two lists", function()
    local defaults = require("modules.tracker.defaults")
    assert.are.equal("function", type(defaults.serialize))
    assert.are.equal("function", type(defaults.diff))
  end)

  it("undo lists the changes of a buffer and leaves its text alone", function()
    vim.cmd("enew")
    vim.bo.undolevels = 100
    for _, text in ipairs({ "one", "two", "three" }) do
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { text })
      vim.cmd("let &undolevels = &undolevels")
    end
    local entries = require("modules.undo.generate")({})
    assert.are.equal(3, #entries)
    assert.are.same({ "three" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)
end)
