-- The log grammar colors every level icon our logger writes
describe("log grammar", function()
  local level = require("lib.logger.structlog.level")

  before_each(function()
    vim.treesitter.language.add("log", { path = vim.fn.getcwd() .. "/parser/log.so" })
  end)

  for name, node in pairs({
    TRACE = "level_trace",
    DEBUG = "level_debug",
    INFO = "level_info",
    WARN = "level_warning",
    ERROR = "level_error",
  }) do
    it("knows the " .. name .. " icon", function()
      local line = "16:02:51 " .. level.name(level[name]) .. " notify: text"
      local root = vim.treesitter.get_string_parser(line, "log"):parse()[1]:root()
      assert.is_false(root:has_error())
      local found = {}
      local function walk(n)
        found[n:type()] = true
        for child in n:iter_children() do
          walk(child)
        end
      end
      walk(root)
      assert.is_true(found[node] or false, node)
    end)
  end
end)
