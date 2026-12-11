local pins = require("modules.mason_pins")

describe("mason pins", function()
  local dir, saved, notify, messages

  before_each(function()
    dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    saved = pins.pins
    notify = vim.notify
    messages = {}
    vim.notify = function(message)
      table.insert(messages, message)
    end
  end)

  after_each(function()
    pins.pins = saved
    vim.notify = notify
    vim.fn.delete(dir, "rf")
  end)

  local function apply(name)
    local result
    pins.apply(name, dir, function(ok)
      result = ok
    end)
    vim.wait(5000, function()
      return result ~= nil
    end)
    return result
  end

  it("prepares, then runs the command in the package's directory", function()
    pins.pins = {
      sample = {
        prepare = function(path)
          vim.fn.writefile({ "x" }, path .. "/prepared")
        end,
        command = { "cp", "prepared", "done" },
      },
    }
    assert.is_true(apply("sample"))
    assert.are.equal(1, vim.fn.filereadable(dir .. "/done"))
    assert.are.same({}, messages)
  end)

  it("leaves other packages alone", function()
    pins.apply("stylua", dir)
    assert.are.same({}, vim.fn.readdir(dir))
  end)

  it("says when the command fails or is missing", function()
    pins.pins = {
      failing = { command = { "sh", "-c", "echo broken >&2; exit 3" } },
      missing = { command = { "venv/bin/python" } },
    }
    assert.is_false(apply("failing"))
    assert.is_truthy(messages[1]:find("could not pin a dependency of failing: broken", 1, true))
    assert.is_false(apply("missing"))
    assert.are.equal(2, #messages)
  end)

  it("pins sqlls and keeps the rest of its package.json", function()
    vim.fn.writefile(
      { '{"name": "@mason/sqlls", "dependencies": {"sql-language-server": "^1.7.1"}}' },
      dir .. "/package.json"
    )
    saved.sqlls.prepare(dir)
    local package = vim.json.decode(table.concat(vim.fn.readfile(dir .. "/package.json"), "\n"))
    assert.are.equal("^1.7.1", package.dependencies["sql-language-server"])
    assert.are.equal(
      "3.16.0",
      package.overrides["sql-language-server"]["vscode-languageserver-protocol"]
    )
  end)

  it("runs after Mason installs a package", function()
    local handler
    package.loaded["mason-registry"] = {
      on = function(_, event, fn)
        assert.are.equal("package:install:success", event)
        handler = fn
      end,
    }
    pins.pins = { sample = { command = { "touch", "done" } } }
    pins.setup()
    package.loaded["mason-registry"] = nil
    handler({
      name = "sample",
      get_install_path = function()
        return dir
      end,
    })
    vim.wait(5000, function()
      return vim.fn.filereadable(dir .. "/done") == 1
    end)
    assert.are.equal(1, vim.fn.filereadable(dir .. "/done"))
  end)
end)
