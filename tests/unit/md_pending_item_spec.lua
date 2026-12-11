-- A lone `-` under a list item is a list item being typed, not a heading (modules/markdown/pending_item)

describe("markdown pending list item", function()
  local pending = require("modules.markdown.pending_item")
  local buf

  local function rows(lines)
    buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    local tree = vim.treesitter.get_parser(buf, "markdown"):parse()[1]
    return pending.rows(tree:root(), buf), tree:root()
  end

  after_each(function()
    package.loaded["render-markdown.handler.markdown"] = nil
    pcall(vim.api.nvim_buf_delete, buf, { force = true })
  end)

  it("is found under a list item and a nested one", function()
    assert.are.same({ { 0, 1 }, { 3, 4 } }, (rows({ "- a", "  -", "- b", "  - c", "    -" })))
  end)

  it("leaves real headings alone", function()
    assert.are.same({}, (rows({ "Title", "---" })))
    assert.are.same({}, (rows({ "Title", "-" })))
    assert.are.same({}, (rows({ "- Title", "  ---" })))
    assert.are.same({}, (rows({ "- a", "  - b" })))
  end)

  it("drops the heading marks there and keeps the rest", function()
    local found, root = rows({ "- a", "  -", "", "Title", "---" })
    assert.are.equal(1, #found)
    local function mark(row, opts)
      return { start_row = row, start_col = 0, opts = opts }
    end
    local bullet = mark(0, { virt_text = { { "x", "RenderMarkdownBullet" } } })
    local real = mark(3, { hl_group = "RenderMarkdownH2Bg" })
    package.loaded["render-markdown.handler.markdown"] = {
      parse = function()
        return {
          mark(0, { hl_group = "RenderMarkdownH2Bg" }),
          mark(0, { sign_text = "x" }),
          mark(1, { conceal_lines = "" }),
          mark(1, { conceal = "" }),
          bullet,
          real,
        }
      end,
    }
    assert.are.same({ bullet, real }, pending.handler.parse({ buf = buf, root = root }))
  end)

  it("undoes the heading highlight", function()
    vim.api.nvim_set_hl(0, "Normal", { fg = 0xabcdef })
    pending.highlight()
    local hl = vim.api.nvim_get_hl(0, { name = "@markup.list.pending.markdown" })
    assert.are.equal(0xabcdef, hl.fg)
    assert.is_true(hl.nocombine)
  end)
end)
