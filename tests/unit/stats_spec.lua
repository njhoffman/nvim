describe(":Stats keys", function()
  local keys = require("modules.stats.commands.keys")
  local records = require("lib.mapper.records")

  before_each(function()
    vim.cmd("silent! %bwipeout!")
    vim.dbglog = function() end
    records.add(false, "n", "<leader>zz", "<cmd>echo<cr>", { desc = "stats test" })
  end)

  for _, kind in ipairs({ "list", "tree", "table" }) do
    it(kind .. " fills a buffer", function()
      keys.stats({ "keys", kind, "buffer" })
      assert.is_true(
        vim.api.nvim_buf_line_count(0) >= 1 and vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] ~= ""
      )
    end)
  end

  it("list names each key", function()
    keys.stats({ "keys", "list", "mapper", "split" })
    local text = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
    assert.is_truthy(text:find("stats test", 1, true))
  end)
end)
