-- rest.nvim's pure Lua dependencies load through package.path instead of a luarocks build.

local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h:h")

local function find_spec(specs, name)
  for _, spec in pairs(specs) do
    if type(spec) == "table" then
      if spec[1] == name then
        return spec
      end
      local found = find_spec(spec, name)
      if found then
        return found
      end
    end
  end
end

describe("lua-mimetypes plugin spec", function()
  local spec, package_path, dir

  before_each(function()
    package_path = package.path
    spec = find_spec(dofile(root .. "/lua/plugins/main.lua"), "lunarmodules/lua-mimetypes")
    dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    vim.fn.writefile({ "return { marker = true }" }, dir .. "/fake_mimetypes.lua")
  end)

  after_each(function()
    package.path = package_path
    package.loaded.fake_mimetypes = nil
    vim.fn.delete(dir, "rf")
  end)

  it("does not build with luarocks", function()
    assert.is_not_nil(spec)
    assert.is_false(spec.build)
  end)

  it("makes modules in the plugin root loadable", function()
    assert.is_false((pcall(require, "fake_mimetypes")))
    spec.config({ dir = dir })
    assert.is_true(require("fake_mimetypes").marker)
  end)

  it("keeps the existing package path", function()
    spec.config({ dir = dir })
    assert.equals(package_path, package.path:sub(1, #package_path))
  end)
end)
