describe("modules.importer", function()
  local importer = require("modules.importer")

  before_each(function()
    vim.g._import_imported = nil
    importer.init({})
  end)

  it("imports a module and passes it to the callback", function()
    package.preload["importer_spec_mod"] = function()
      return { value = 1 }
    end
    package.loaded["importer_spec_mod"] = nil
    local got
    importer.import("importer_spec_mod", function(mod)
      got = mod.value
    end)
    assert.are.equal(1, got)
    package.preload["importer_spec_mod"] = nil
    package.loaded["importer_spec_mod"] = nil
  end)

  it("survives a module that fails to load, and restores print", function()
    local real = print
    assert.is_true((pcall(importer.import, "importer_spec_missing", nil, { hide_errors = true })))
    assert.are.equal(real, print)
  end)

  it("compares benchmark snapshots by key", function()
    local delta = require("modules.importer.util").diff({ a = 1, b = 2 }, { b = 2, c = 3 })
    assert.are.same({ added = { 3 }, removed = { 1 } }, delta)
  end)

  it("creates its commands", function()
    for _, name in ipairs({ "Import", "Reload", "ImportStatus" }) do
      assert.are.equal(2, vim.fn.exists(":" .. name))
    end
  end)

  it("leaves the names of installed plugins alone", function()
    for _, name in ipairs({
      "import",
      "frecency",
      "u",
      "telescope/_extensions/frecency",
      "file_history",
      "telescope-helpgrep",
      "treesitter-matchup",
      "nerdy",
    }) do
      assert.are.equal(0, vim.fn.isdirectory(vim.fn.getcwd() .. "/lua/" .. name), name)
    end
  end)
end)
