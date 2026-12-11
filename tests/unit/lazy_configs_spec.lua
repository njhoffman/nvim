-- The config files that utils/lazy/configs.lua puts in place of a spec's own settings.

describe("utils.lazy.configs", function()
  local configs = require("utils.lazy.configs")
  local state = require("utils.lazy.state")

  before_each(function()
    for key in pairs(state.configs_replaced) do
      state.configs_replaced[key] = nil
    end
  end)

  -- lua/configs/glance.lua exists; glance-none.lua does not
  it("records the settings that a config file replaces", function()
    configs.apply({ { "x/glance.nvim", opts = { a = 1 }, config = function() end } })
    assert.are.same({ glance = { "opts", "config" } }, state.configs_replaced)
  end)

  it("records nothing for a spec without settings, also when it is applied again", function()
    local spec = { "x/glance.nvim" }
    configs.apply({ spec })
    configs.apply({ spec })
    assert.are.same({}, state.configs_replaced)
  end)

  it("ignores empty opts and plugins without a config file", function()
    configs.apply({ { "x/glance.nvim", opts = {} }, { "x/glance-none", opts = { a = 1 } } })
    assert.are.same({}, state.configs_replaced)
  end)
end)
