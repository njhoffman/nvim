local root = vim.fn.getcwd()

describe("skeletons", function()
  local path

  before_each(function()
    local stdpath = vim.fn.stdpath
    vim.fn.stdpath = function(what)
      return what == "config" and root or stdpath(what)
    end
    dofile(root .. "/lua/core/autocommands/skeletons.lua")
    path = vim.fn.tempname() .. ".py"
  end)

  after_each(function()
    vim.fn.stdpath = nil
    vim.api.nvim_del_augroup_by_name("templates")
    vim.cmd("silent! %bwipeout!")
  end)

  local function settle()
    vim.wait(60)
    return vim.api.nvim_buf_get_lines(0, 0, -1, false)
  end

  it("fills a new named file", function()
    vim.cmd.edit(path)
    vim.bo.filetype = "python"
    local lines = settle()
    assert.is_true(#lines > 1 or lines[1] ~= "")
  end)

  it("keeps text in an unnamed buffer", function()
    vim.cmd.enew()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "import os" })
    vim.bo.filetype = "python"
    assert.are.same({ "import os" }, settle())
  end)

  it("keeps text in a named file that is not on disk yet", function()
    vim.cmd.edit(path)
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "x = 1" })
    vim.bo.filetype = "python"
    assert.are.same({ "x = 1" }, settle())
  end)

  it("leaves remote files alone", function()
    vim.cmd.enew()
    vim.api.nvim_buf_set_name(0, "scp://host/x.py")
    vim.bo.filetype = "python"
    assert.are.same({ "" }, settle())
  end)

  it("leaves another current buffer alone", function()
    vim.cmd.edit(path)
    vim.bo.filetype = "python"
    vim.cmd.enew()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "unsaved" })
    assert.are.same({ "unsaved" }, settle())
  end)
end)
