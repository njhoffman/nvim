local scopes = require("modules.integrations.scopes")

local xml = [[
<dict><key>scope</key>
  <string>keyword, keyword.operator.word,
  entity.name.class</string></dict>
<dict><key>scope</key><string>meta.class &gt; keyword.control</string></dict>
<dict><key>scope</key><string>keyword</string></dict>
]]

describe("integrations scopes", function()
  it("reads a theme's scopes once each", function()
    assert.are.same(
      { "entity.name.class", "keyword", "keyword.operator.word", "meta.class > keyword.control" },
      scopes.parse(xml)
    )
  end)

  it("guesses by the closest parent scope", function()
    local groups = { keyword = "Keyword", ["keyword.operator"] = "Operator" }
    assert.are.equal("Operator", scopes.guess("keyword.operator.word", groups))
    assert.are.equal("Keyword", scopes.guess("meta.class > keyword.control", groups))
    assert.are.equal("", scopes.guess("keywords", groups))
  end)

  it("writes a Lua file with both maps", function()
    local lines = scopes.report({ Keyword = "keyword", Operator = "keyword.operator" }, xml)
    local result = loadstring(table.concat(lines, "\n"))()
    assert.are.equal("keyword", result.used.Keyword)
    assert.are.equal("Operator", result.theme["keyword.operator.word"])
    assert.are.equal("", result.theme["entity.name.class"])
  end)

  it("knows every group of the bat export", function()
    local map = require("core.commands.colorscheme_export").scope_map
    assert.are.equal("comment, punctuation.definition.comment", map.Comment)
    assert.is_truthy(loadstring(table.concat(scopes.report(map, xml), "\n")))
  end)

  it("reports a missing file instead of failing", function()
    require("modules.integrations").setup()
    local notify, message = vim.notify, nil
    vim.notify = function(msg)
      message = msg
    end
    vim.cmd("Integrations scopes /nonexistent/x.tmTheme")
    vim.notify = notify
    assert.is_truthy(message:find("can't read /nonexistent/x.tmTheme", 1, true))
  end)
end)
