-- lazy.nvim's help tags step: skipped for plugins whose doc/ has no help files.

local helptags = require("utils.lazy.helptags")

describe("utils.lazy.helptags", function()
  local dir

  local function add(path)
    local file = dir .. "/" .. path
    vim.fn.mkdir(vim.fs.dirname(file), "p")
    vim.fn.writefile({ "*lazy-helptags-spec*" }, file)
  end

  -- Run the real :helptags in a child Neovim: here, luassert replaces the assert() it calls.
  local function helptags_error(path)
    local result = vim
      .system(
        { vim.v.progpath, "--clean", "--headless", "-c", "helptags " .. path, "-c", "qa!" },
        { text = true, timeout = 10000 }
      )
      :wait()
    return result.stderr
  end

  -- a stand-in for lazy.manage.task.plugin that counts its runs
  local function tasks()
    local fake = { runs = 0 }
    fake.docs = {
      run = function()
        fake.runs = fake.runs + 1
        return "ran"
      end,
    }
    return fake
  end

  before_each(function()
    dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
  end)

  after_each(function()
    vim.fn.delete(dir, "rf")
    pcall(vim.api.nvim_del_augroup_by_name, "LazyHelptags")
  end)

  it("finds the files :helptags would", function()
    for _, path in ipairs({ "a/x.txt", "b/sub/x.txt", "c/x.frx" }) do
      add(path)
      local sub = dir .. "/" .. path:sub(1, 1)
      assert.is_true(helptags.has_help_files(sub))
      assert.equals("", helptags_error(sub))
    end
  end)

  it("finds nothing where :helptags fails", function()
    add("doc/DEVELOPMENT.md")
    assert.is_false(helptags.has_help_files(dir .. "/doc"))
    assert.matches("E151", helptags_error(dir .. "/doc"))
  end)

  it("skips the docs task without help files", function()
    add("doc/DEVELOPMENT.md")
    local fake = tasks()
    helptags.patch(fake)
    fake.docs.run({ plugin = { dir = dir } })
    assert.equals(0, fake.runs)
  end)

  it("runs the docs task with help files, or with no doc/", function()
    local fake = tasks()
    helptags.patch(fake)
    assert.equals("ran", fake.docs.run({ plugin = { dir = dir } }))
    add("doc/x.txt")
    assert.equals("ran", fake.docs.run({ plugin = { dir = dir } }))
    assert.equals(2, fake.runs)
  end)

  it("wraps the task once", function()
    local fake = tasks()
    helptags.patch(fake)
    local run = fake.docs.run
    helptags.patch(fake)
    assert.equals(run, fake.docs.run)
  end)

  it("ignores a task module of another shape", function()
    for _, other in ipairs({ {}, { docs = true }, { docs = {} } }) do
      assert.has_no.errors(function()
        helptags.patch(other)
      end)
    end
  end)

  it("patches when a lazy.nvim operation starts", function()
    local fake = tasks()
    local saved = package.loaded["lazy.manage.task.plugin"]
    package.loaded["lazy.manage.task.plugin"] = fake
    helptags.setup()
    vim.api.nvim_exec_autocmds("User", { pattern = "LazyUpdatePre", modeline = false })
    package.loaded["lazy.manage.task.plugin"] = saved
    assert.is_true(fake.docs.checks_help_files)
  end)
end)
