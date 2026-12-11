-- Plugin configs and keys that once logged errors: they must load against the installed plugins.

local root = vim.fn.getcwd()

local function read(path)
  return table.concat(vim.fn.readfile(root .. "/" .. path), "\n")
end

describe("plugin configs", function()
  local saved

  before_each(function()
    saved = {}
    for _, name in ipairs({ "sniprun", "mini.test" }) do
      saved[name] = package.loaded[name]
    end
  end)

  after_each(function()
    for _, name in ipairs({ "sniprun", "mini.test" }) do
      package.loaded[name] = saved[name]
    end
  end)

  it("gives sniprun highlights Neovim accepts", function()
    local opts
    package.loaded["sniprun"] = {
      setup = function(o)
        opts = o
      end,
    }
    dofile(root .. "/lua/configs/sniprun.lua")
    local ns = vim.api.nvim_create_namespace("log_errors_spec")
    for group, styles in pairs(opts.snipruncolors) do
      assert.has_no.errors(function()
        vim.api.nvim_set_hl(ns, group, styles)
      end)
    end
  end)

  it("sets mini.test up by its module name", function()
    local called = false
    package.loaded["mini.test"] = {
      setup = function()
        called = true
      end,
    }
    dofile(root .. "/lua/configs/mini-test.lua")
    assert.is_true(called)
  end)

  it("leaves mason-lspconfig to core.lsp.servers, after nvim-lspconfig", function()
    for line in vim.gsplit(read("lua/configs/mason/init.lua"), "\n") do
      if not line:match("^%s*%-%-") then
        assert.is_nil(line:find("mason-lspconfig", 1, true))
      end
    end
  end)

  it("leaves nvim-github-codesearch to the plugin", function()
    assert.are.equal(0, vim.fn.filereadable(root .. "/lua/nvim-github-codesearch.lua"))
  end)
end)

describe("the Esc keys", function()
  it("do not need smoothie or mini.jump to be loaded", function()
    local keymaps = read("lua/core/keymaps.lua")
    assert.is_nil(keymaps:find("<cmd>call smoothie#stop", 1, true))
    assert.is_nil(keymaps:find("<cmd>lua MiniJump", 1, true))
  end)
end)
