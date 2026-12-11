describe("configs.nvim-dap", function()
  local dap, opened, tmp

  before_each(function()
    vim.cmd("silent! %bwipeout!")
    opened = 0
    dap = {
      adapters = {},
      configurations = {},
      listeners = { before = { launch = {}, attach = {} } },
    }
    package.loaded["dap"] = dap
    package.loaded["dap-view"] = {
      open = function()
        opened = opened + 1
      end,
    }
    package.loaded["nvim-dap-virtual-text"] = {}
    package.loaded["configs.nvim-dap"] = nil
    require("configs.nvim-dap")
    tmp = vim.fn.tempname()
    vim.fn.mkdir(tmp .. "/src", "p")
  end)

  after_each(function()
    vim.cmd("silent! %bwipeout!")
    vim.fn.delete(tmp, "rf")
    for _, name in ipairs({ "dap", "dap-view", "nvim-dap-virtual-text", "configs.nvim-dap" }) do
      package.loaded[name] = nil
    end
  end)

  local function adapter(name, config)
    local result
    dap.adapters[name](function(value)
      result = value
    end, config)
    return result
  end

  it("gives every configuration a known adapter", function()
    for lang, configs in pairs(dap.configurations) do
      assert.is_true(#configs > 0, lang)
      for _, config in ipairs(configs) do
        assert.is_function(dap.adapters[config.type], config.name)
      end
    end
    assert.is_not_nil(dap.configurations.lua)
    assert.is_not_nil(dap.configurations.python)
  end)

  it("connects Lua to the given server", function()
    assert.are.same({ type = "server", host = "127.0.0.1", port = 8086 }, adapter("nlua", {}))
    assert.are.equal(9000, adapter("nlua", { port = 9000 }).port)
  end)

  it("starts debugpy to run Python, and connects to attach", function()
    assert.are.equal("executable", adapter("python", { request = "launch" }).type)
    local attach = adapter("python", { request = "attach", connect = { port = 7000 } })
    assert.are.same({ type = "server", host = "127.0.0.1", port = 7000 }, attach)
  end)

  it("runs Python from a virtual environment above the file", function()
    local env = vim.env.VIRTUAL_ENV
    vim.env.VIRTUAL_ENV = nil
    vim.fn.mkdir(tmp .. "/.venv/bin", "p")
    local bin = tmp .. "/.venv/bin/python"
    vim.fn.writefile({ "#!/bin/sh" }, bin)
    vim.fn.setfperm(bin, "rwxr-xr-x")
    vim.cmd.edit(tmp .. "/src/a.txt")
    assert.are.equal(bin, dap.configurations.python[1].pythonPath())
    vim.env.VIRTUAL_ENV = env
  end)

  it("opens the view with a session", function()
    dap.listeners.before.launch.dap_view()
    dap.listeners.before.attach.dap_view()
    assert.are.equal(2, opened)
  end)
end)

describe("modules.debug_lua", function()
  it("only runs a Lua file on disk", function()
    local notify, started = vim.notify, vim.fn.jobstart
    local message, jobs = nil, 0
    vim.notify = function(text)
      message = text
    end
    vim.fn.jobstart = function()
      jobs = jobs + 1
    end
    vim.cmd("enew!")
    vim.bo.filetype = "lua"
    require("modules.debug_lua").run_this()
    vim.notify, vim.fn.jobstart = notify, started
    assert.are.equal("Not a Lua file on disk", message)
    assert.are.equal(0, jobs)
  end)
end)

describe("Markdown injections", function()
  it("do not combine HTML blocks, which makes every parse scan the whole file", function()
    local path = vim.fn.getcwd() .. "/queries/markdown/injections.scm"
    local text = table.concat(vim.fn.readfile(path), "\n")
    assert.is_nil(text:find("injection.combined", 1, true))
    local langs = {}
    local query = vim.treesitter.query.parse("markdown", text)
    for _, name in ipairs(query.captures) do
      langs[name] = true
    end
    assert.is_true(langs["injection.content"] and langs["injection.language"])
  end)
end)

describe("CodeCompanion history", function()
  it("is configured as an extension", function()
    local history = require("configs.codecompanion.extensions").history
    assert.is_true(history.enabled and history.opts.auto_save)
  end)
end)
