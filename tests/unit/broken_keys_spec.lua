-- Keys, options and file types that were broken by typos or leaked into other buffers
local root = vim.fn.getcwd()

local function read(path)
  return table.concat(vim.fn.readfile(root .. "/" .. path), "\n")
end

describe("core/keymaps.lua", function()
  it("names a real command after every <cmd>", function()
    local bad = {}
    for line in vim.gsplit(read("lua/core/keymaps.lua"), "\n") do
      local name = not line:match("^%s*%-%-") and line:match("<cmd>([%w_]+)")
      -- require is Lua, not an Ex command
      if name == "require" then
        bad[#bad + 1] = line
      end
    end
    assert.are.same({}, bad)
  end)

  it("has no <C-w> that lost its bracket", function()
    assert.is_nil(read("lua/core/keymaps.lua"):find(">C-w>", 1, true))
  end)
end)

describe("grepprg", function()
  it("runs ripgrep", function()
    assert.is_truthy(read("lua/core/options/vim.lua"):find('opt("grepprg", "rg --vimgrep', 1, true))
  end)
end)

describe("ftplugins", function()
  before_each(function()
    vim.cmd("silent! %bwipeout!")
    vim.cmd.enew()
  end)

  it("lua.lua maps <F5> in its buffer only", function()
    vim.bo.filetype = "lua"
    vim.cmd.source(root .. "/after/ftplugin/lua.lua")
    assert.are.equal(1, vim.fn.maparg("<F5>", "n", false, true).buffer)
  end)

  it("vue.lua finds the next block, in its buffer only", function()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "<template>", "  x", "<script>", "<style>" })
    vim.cmd.source(root .. "/after/ftplugin/vue.lua")
    local map = vim.fn.maparg("]]", "n", false, true)
    assert.are.equal(1, map.buffer)
    map.callback()
    assert.are.equal(3, vim.fn.line("."))
  end)

  it("c.lua leaves the global indent alone", function()
    vim.go.shiftwidth = 8
    vim.cmd.source(root .. "/after/ftplugin/c.lua")
    assert.are.equal(8, vim.go.shiftwidth)
    assert.are.equal(2, vim.bo.shiftwidth)
  end)
end)

describe("modules.psl", function()
  local psl = require("modules.psl")

  it("adds its matches once and removes them for other file types", function()
    vim.cmd.enew()
    vim.bo.filetype = "html"
    psl.attach()
    psl.attach()
    psl.sync()
    assert.are.equal(7, #vim.fn.getmatches())
    vim.cmd.enew()
    vim.bo.filetype = "text"
    psl.sync()
    assert.are.equal(0, #vim.fn.getmatches())
  end)
end)

describe("utils.core.cmdAbbr", function()
  local utils = require("utils.core")

  local function type_keys(keys)
    vim.api.nvim_feedkeys(vim.keycode(keys), "tx", false)
  end

  before_each(function()
    utils.cmdAbbr("Zfoo", "let g:zfoo =")
    vim.g.zfoo = 0
  end)

  after_each(function()
    vim.keymap.del("ca", "Zfoo")
  end)

  it("expands after a colon", function()
    type_keys(":Zfoo 5<CR>")
    assert.are.equal(5, vim.g.zfoo)
  end)

  it("is literal in a search", function()
    vim.cmd.enew()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "x", "Zfoo y" })
    type_keys("/Zfoo y<CR>")
    assert.are.equal("Zfoo y", vim.fn.getreg("/"))
  end)
end)

describe("core.commands.reload", function()
  it("runs a top-level module once", function()
    local stdpath, cwd = vim.fn.stdpath, vim.fn.getcwd()
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir .. "/lua", "p")
    vim.fn.writefile({ "vim.g.zreload = (vim.g.zreload or 0) + 1" }, dir .. "/lua/zreload.lua")
    vim.opt.rtp:append(dir)
    vim.fn.stdpath = function(what)
      return what == "config" and dir or stdpath(what)
    end
    require("zreload")
    vim.g.zreload = 0
    vim.cmd.enew()
    local ok, err = pcall(function()
      require("core.commands.reload")({ siblings = true, extended = true })({
        fargs = { dir .. "/lua/zreload.lua" },
      })
    end)
    vim.fn.stdpath = stdpath
    vim.opt.rtp:remove(dir)
    vim.fn.chdir(cwd)
    assert.is_true(ok, err)
    assert.are.equal(1, vim.g.zreload)
  end)
end)
