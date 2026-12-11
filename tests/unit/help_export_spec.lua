describe("export_help_files", function()
  it("copies the help files but not the template, and builds tags", function()
    local help = require("core.commands.help")
    local dest = vim.fn.stdpath("data") .. "/site/doc"
    -- the export writes there, so never run against the real data directory
    assert.is_truthy(vim.env.NVIM_TEST_HOME)
    assert.are.equal(1, (dest:find(vim.env.NVIM_TEST_HOME, 1, true)))
    local notify, message = vim.notify, nil
    vim.notify = function(msg)
      message = msg
    end
    -- Neovim's own :helptags calls assert(), which the test framework replaces
    local luassert = assert
    _G.assert = function(value, msg)
      return value or error(msg or "assertion failed")
    end
    local ok, err = pcall(help.export_help_files)
    _G.assert = luassert
    vim.notify = notify
    assert.is_truthy(message and message:find("Exported %d+ help files"), err)
    assert.are.equal(0, vim.fn.filereadable(dest .. "/_template.txt"))
    assert.is_true(#vim.fn.glob(dest .. "/*.txt", false, true) > 0)
    assert.is_true(ok, err)
    assert.are.equal(1, vim.fn.filereadable(dest .. "/tags"))
  end)
end)
