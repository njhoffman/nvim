local backups = require("modules.save_backups")

describe("modules.save_backups", function()
  local dir
  local now = os.time({ year = 2026, month = 6, day = 1, hour = 12 })

  local function touch(name)
    vim.fn.writefile({ "x" }, dir .. "/" .. name)
  end

  before_each(function()
    dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
  end)

  after_each(function()
    vim.fn.delete(dir, "rf")
  end)

  it("deletes only backups named more than 90 days ago", function()
    touch("%home%me%old.lua-202602011200")
    touch("%home%me%new.lua-202605311200")
    assert.are.equal(1, backups.prune(dir, now))
    assert.are.same({ "%home%me%new.lua-202605311200" }, vim.fn.readdir(dir))
  end)

  it("keeps the boundary and goes by the name, not the file's date", function()
    local limit = os.date("%Y%m%d%H%M", now - 90 * 24 * 60 * 60)
    touch("a-" .. limit)
    touch("b-202605311200")
    vim.uv.fs_utime(dir .. "/b-202605311200", 0, 0)
    assert.are.equal(0, backups.prune(dir, now))
  end)

  it("keeps files without a time, folders and links", function()
    touch("plain~")
    touch("report-2023")
    vim.fn.mkdir(dir .. "/folder-202001010000")
    vim.uv.fs_symlink(dir .. "/plain~", dir .. "/link-202001010000")
    assert.are.equal(0, backups.prune(dir, now))
    assert.are.equal(4, #vim.fn.readdir(dir))
  end)

  it("does nothing without the folder", function()
    assert.are.equal(0, backups.prune(dir .. "/missing", now))
  end)
end)
