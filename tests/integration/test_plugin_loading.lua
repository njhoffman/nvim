-- Integration tests for the config's own module loading: vim.import and the directories it loads from.

local new_set = MiniTest.new_set
local expect = MiniTest.expect
local root = vim.fs.dirname(
  vim.fs.dirname(vim.fs.dirname(vim.fs.abspath(debug.getinfo(1, "S").source:sub(2))))
)

local T = new_set()

T["layout"] = new_set({
  parametrize = { { "core" }, { "configs" }, { "lib" }, { "modules" }, { "plugins" }, { "utils" } },
})

T["layout"]["has the lua directory"] = function(name)
  expect.equality(vim.fn.isdirectory(root .. "/lua/" .. name), 1)
end

T["importer"] = new_set({
  hooks = {
    pre_case = function()
      require("core.globals.importer")
    end,
  },
})

T["importer"]["loads a module"] = function()
  expect.equality(vim.import("lib.lodash"), require("lib.lodash"))
end

T["importer"]["survives a module that does not exist"] = function()
  local notify = vim.notify
  vim.notify = function() end
  local ok = pcall(vim.import, "definitely_nonexistent_module_12345")
  vim.notify = notify
  expect.equality(ok, true)
end

return T
