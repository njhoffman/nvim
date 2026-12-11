describe("configs.telescope.idle", function()
  local idle = require("configs.telescope.idle")
  local loads, recorded, path

  before_each(function()
    vim.cmd("silent! %bwipeout!")
    loads, recorded = 0, {}
    path = vim.fn.tempname()
    vim.fn.writefile({ "x" }, path)
  end)

  after_each(function()
    pcall(vim.api.nvim_del_augroup_by_name, "TelescopeFrecency")
    pcall(vim.api.nvim_del_augroup_by_name, "TelescopeIdleLoad")
    vim.fn.delete(path)
  end)

  local function load()
    loads = loads + 1
    vim.api.nvim_create_autocmd("BufWinEnter", {
      group = vim.api.nvim_create_augroup("TelescopeFrecency", { clear = true }),
      callback = function(args)
        table.insert(recorded, vim.api.nvim_buf_get_name(args.buf))
      end,
    })
  end

  it("loads once when the cursor rests, and records the open files", function()
    idle.setup(load)
    vim.cmd.edit(path)
    local opened = vim.api.nvim_buf_get_name(0)
    assert.are.equal(0, loads)
    vim.api.nvim_exec_autocmds("CursorHold", {})
    vim.api.nvim_exec_autocmds("CursorHold", {})
    assert.are.equal(1, loads)
    assert.are.same({ opened }, recorded)
  end)

  it("loads before the first save", function()
    idle.setup(load)
    vim.cmd.edit(path)
    vim.cmd("silent write")
    assert.are.equal(1, loads)
  end)

  it("skips buffers without a file", function()
    idle.setup(load)
    vim.cmd("enew")
    vim.cmd("help")
    vim.api.nvim_exec_autocmds("CursorHold", {})
    assert.are.same({}, recorded)
  end)
end)
