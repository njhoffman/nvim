-- lazy.nvim's add_to_rtp without rescanning the disk on every plugin load.

local rtp = require("utils.lazy.rtp")
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

describe("utils.lazy.rtp", function()
  local dir, saved, original
  local names = { "lazy.core.loader", "lazy.core.config" }
  local modules = {}

  local function make(path)
    vim.fn.mkdir(dir .. "/" .. path, "p")
    return dir .. "/" .. path
  end

  before_each(function()
    saved = vim.go.runtimepath
    original = vim.api.nvim_get_runtime_file
    dir = vim.uv.fs_realpath(vim.fn.tempname():match("^(.*)/")) .. "/rtp"
    for _, name in ipairs(names) do
      modules[name] = package.loaded[name]
    end
  end)

  after_each(function()
    vim.api.nvim_get_runtime_file = original
    vim.go.runtimepath = saved
    for _, name in ipairs(names) do
      package.loaded[name] = modules[name]
      package.preload[name] = nil
    end
    vim.fn.delete(dir, "rf")
  end)

  -- the runtimepath after loading the plugins with one add_to_rtp
  local function load_all(add, start, plugins, between)
    vim.go.runtimepath = table.concat(start, ",")
    for i, plugin in ipairs(plugins) do
      add({ dir = plugin })
      if between and i == 1 then
        between()
      end
    end
    return vim.go.runtimepath
  end

  -- lazy.nvim's own function, taken from its source, so the test needs none of its other modules
  local function lazy_add_to_rtp(me)
    local source = table.concat(vim.fn.readfile(lazypath .. "/lua/lazy/core/loader.lua"), "\n")
    local body = assert(source:match("\nfunction M%.add_to_rtp(.-\nend)\n"))
    local chunk = assert(loadstring("local Config, Util = ...\nreturn function" .. body))
    return chunk({ me = me }, {
      is_win = false,
      norm = function(p)
        return p
      end,
    })
  end

  local function patched(me)
    package.loaded["lazy.core.config"] = { me = me }
    local loader = { add_to_rtp = function() end }
    rtp.patch(loader)
    return loader.add_to_rtp
  end

  for label, with in pairs({ ["with lazy.nvim"] = true, ["without lazy.nvim"] = false }) do
    it("gives the same runtimepath as lazy.nvim, " .. label, function()
      local me = make("lazy.nvim")
      local start = { make("config"), make("runtime"), make("config/after"), dir .. "/missing" }
      if with then
        table.insert(start, 2, me)
      end
      make("b/after")
      local plugins = { make("a"), make("b"), make("c") }
      local extra = make("extra")
      local function between()
        vim.opt.runtimepath:append(extra)
      end

      for _, change in ipairs({ false, between }) do
        local expected = load_all(lazy_add_to_rtp(me), start, plugins, change or nil)
        assert.equal(expected, load_all(patched(me), start, plugins, change or nil))
      end
    end)
  end

  it("scans the disk once, and again after another change", function()
    local scans = 0
    vim.api.nvim_get_runtime_file = function(...)
      scans = scans + 1
      return original(...)
    end
    local add = patched(make("lazy.nvim"))
    vim.go.runtimepath = make("config")
    for _, name in ipairs({ "a", "b", "c" }) do
      add({ dir = make(name) })
    end
    assert.equal(1, scans)
    vim.opt.runtimepath:append(make("extra"))
    add({ dir = make("d") })
    assert.equal(2, scans)
  end)

  it("patches the loader when lazy.nvim requires it", function()
    local fake = make("fake")
    make("fake/lua/lazy/core")
    vim.fn.writefile(
      { "return { add_to_rtp = function() end, other = 1 }" },
      fake .. "/lua/lazy/core/loader.lua"
    )
    package.loaded["lazy.core.loader"] = nil
    rtp.setup(fake)
    local calls, patch = 0, rtp.patch
    rtp.patch = function(loader)
      calls = calls + 1
      return patch(loader)
    end
    local ok, loader = pcall(require, "lazy.core.loader")
    rtp.patch = patch
    assert.is_true(ok)
    assert.equal(1, loader.other)
    assert.equal(1, calls)
    assert.is_nil(package.preload["lazy.core.loader"])
  end)

  it("leaves lazy.nvim alone when the loader is missing or different", function()
    rtp.setup(make("nothing"))
    assert.is_nil(package.preload["lazy.core.loader"])
    local loader = { other = 1 }
    rtp.patch(loader)
    rtp.patch(nil)
    assert.same({ other = 1 }, loader)
  end)
end)
