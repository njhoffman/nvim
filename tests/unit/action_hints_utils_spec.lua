describe("action-hints throttle", function()
  it("reports a failing provider once", function()
    local utils = require("action-hints.utils")
    local state = require("action-hints.state")
    local notify, messages, calls = vim.notify, {}, 0
    vim.notify = function(msg)
      table.insert(messages, msg)
    end
    for _ = 1, 2 do
      utils.throttle(function()
        calls = calls + 1
        error("boom")
      end, 1, {}, "spec")
      local want = calls + 1
      vim.wait(1000, function()
        return calls == want and state.timers.spec == nil
      end, 5)
    end
    vim.notify = notify
    assert.are.equal(2, calls)
    assert.are.equal(1, #messages)
    assert.is_truthy(messages[1]:find("action%-hints spec: .*boom"))
  end)
end)
