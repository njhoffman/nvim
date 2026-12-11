describe(":checkhealth core", function()
  local dir

  before_each(function()
    dir = vim.fn.tempname()
    for _, path in ipairs({
      "config/lua/mini/init.lua",
      "config/lua/mine/init.lua",
      "config/lua/yanky.lua",
      "config/lua/telescope/_extensions/own.lua",
      "lazy/mini.nvim/lua/mini/init.lua",
      "lazy/other/lua/other/init.lua",
      "lazy/yanky.nvim/lua/yanky/init.lua",
      "lazy/telescope.nvim/lua/telescope/init.lua",
      "lazy/empty/README",
    }) do
      vim.fn.mkdir(dir .. "/" .. vim.fs.dirname(path), "p")
      vim.fn.writefile({}, dir .. "/" .. path)
    end
  end)

  after_each(function()
    vim.fn.delete(dir, "rf")
  end)

  it("finds the modules that hide a plugin's", function()
    assert.are.same(
      { mini = { "mini.nvim" }, yanky = { "yanky.nvim" } },
      require("core.health").shadowed(dir .. "/config", dir .. "/lazy")
    )
  end)

  it("runs", function()
    vim.cmd("checkhealth core")
    local text
    -- the report is filled in later
    vim.wait(5000, function()
      text = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
      return text:find("External tools", 1, true) ~= nil
    end, 20)
    assert.is_truthy(text:find("External tools", 1, true))
    assert.is_nil(text:find("Failed to run", 1, true))
  end)
end)
