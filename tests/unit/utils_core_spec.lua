describe("utils.core", function()
  local utils = require("utils.core")

  it("sets an option in the given scopes", function()
    local a, b = {}, {}
    utils.opt("x", 1, { a, b })
    assert.are.same({ { x = 1 }, { x = 1 } }, { a, b })
  end)

  it("splits a string", function()
    local function list(...)
      local parts = {}
      for part in utils.split(...) do
        parts[#parts + 1] = part
      end
      return parts
    end
    assert.are.same({ "a", "b" }, list("a b"))
    assert.are.same({ "a", "b c" }, list("a;b c", "%;"))
  end)

  it("abbreviates in one buffer only", function()
    vim.cmd.enew()
    utils.ftAbbr("teh", "the")
    vim.cmd.normal("iteh cat")
    assert.are.equal("the cat", vim.api.nvim_get_current_line())
    vim.cmd("enew!")
    vim.cmd.normal("iteh cat")
    assert.are.equal("teh cat", vim.api.nvim_get_current_line())
    vim.cmd("enew!")
  end)

  it("writes and appends to a file, and returns an error when it cannot", function()
    local path = vim.fn.tempname()
    assert.is_nil(utils.writeToFile(path, "one", "w"))
    assert.is_nil(utils.writeToFile(path, "two", "a"))
    assert.are.same({ "one", "two" }, vim.fn.readfile(path))
    assert.is_string(utils.writeToFile(path .. "/no/such", "x", "w"))
    vim.fn.delete(path)
  end)
end)
