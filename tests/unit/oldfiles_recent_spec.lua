local recent = require("modules.oldfiles.recent")

describe("modules.oldfiles.recent", function()
  local saved, dir

  before_each(function()
    saved = vim.o.shadafile
    dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
  end)

  after_each(function()
    vim.o.shadafile = saved
    vim.fn.delete(dir, "rf")
  end)

  it("merges lists in order without duplicates", function()
    assert.are.same({ "b", "a", "c" }, recent.merge({ "b", "a" }, { "a", "c", "b" }))
  end)

  it("moves a saved file to the front", function()
    vim.v.oldfiles = { "/x/one", "/x/two" }
    recent.add("/x/two")
    assert.are.same({ "/x/two", "/x/one" }, vim.v.oldfiles)
  end)

  it("reads other sessions' files and leaves registers alone", function()
    local shada, file = dir .. "/main.shada", dir .. "/seen.txt"
    vim.fn.writefile({ "text" }, file)
    vim
      .system({
        vim.v.progpath,
        "--headless",
        "-u",
        "NONE",
        "-i",
        shada,
        -- the default leaves out files under /tmp
        "--cmd",
        "set shada='100,<50",
        file,
        "-c",
        "call setreg('a', 'theirs')",
        "-c",
        "qall",
      })
      :wait(5000)
    vim.o.shadafile = shada
    vim.v.oldfiles = { "/x/mine" }
    vim.fn.setreg("a", "mine")
    recent.refresh()
    assert.are.equal("mine", vim.fn.getreg("a"))
    assert.is_true(vim.tbl_contains(vim.v.oldfiles, file))
    assert.is_true(vim.tbl_contains(vim.v.oldfiles, "/x/mine"))
  end)

  it("does nothing without a shada file", function()
    vim.o.shadafile = "NONE"
    vim.v.oldfiles = { "/x/mine" }
    recent.refresh()
    assert.are.same({ "/x/mine" }, vim.v.oldfiles)
  end)
end)
