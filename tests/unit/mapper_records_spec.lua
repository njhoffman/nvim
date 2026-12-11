describe("lib.mapper records", function()
  local mapper = require("lib.mapper")

  it("records each global key", function()
    mapper.map({ "n", "x" }, "<leader>zq1", "<cmd>echo<cr>", { desc = "one" })
    assert.are.equal("<cmd>echo<cr>", mapper.tree.n["<leader>zq1"])
    assert.are.equal("<cmd>echo<cr>", mapper.tree.x["<leader>zq1"])
  end)

  it("does not record buffer keys", function()
    mapper.map("n", "<leader>zq2", "<cmd>echo<cr>", { buffer = 0 })
    assert.is_nil(mapper.tree.n["<leader>zq2"])
  end)

  it("keeps the earlier versions of a key", function()
    mapper.map("n", "<leader>zq3", "<cmd>echo 1<cr>")
    mapper.map("n", "<leader>zq3", "<cmd>echo 2<cr>")
    mapper.map("n", "<leader>zq3", "<cmd>echo 3<cr>")
    local found = vim.iter(mapper.list):find(function(_, record)
      return record.lhs == "<leader>zq3"
    end)
    local record = mapper.list[found]
    assert.are.equal("<cmd>echo 3<cr>", record.rhs)
    assert.are.same(
      { "<cmd>echo 1<cr>", "<cmd>echo 2<cr>" },
      vim.tbl_map(function(old)
        return old.rhs
      end, record.history)
    )
  end)
end)
