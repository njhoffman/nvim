-- A `-` typed under a list item turns the item's text into a heading until something follows the
-- dash: CommonMark reads a lone `-` there as a heading underline. Keeps it looking like a list.

local M = {}

local query

-- Rows (0-based, first and last) of each such heading.
---@param root TSNode
---@param buf integer
---@return integer[][]
M.rows = function(root, buf)
  query = query
    or vim.treesitter.query.parse(
      "markdown",
      "(list_item (setext_heading (setext_h2_underline) @underline) @heading)"
    )
  local rows = {}
  for id, node in query:iter_captures(root, buf) do
    if query.captures[id] == "underline" then
      if vim.trim(vim.treesitter.get_node_text(node, buf)) == "-" then
        local heading = node:parent()
        rows[#rows + 1] = { (heading:range()), (node:range()) }
      end
    end
  end
  return rows
end

-- A mark that render-markdown made for the heading in `range`: its colors, its sign, or whatever
-- hides the dash
local is_heading_mark = function(range, mark)
  local opts = mark.opts
  if mark.start_row < range[1] or mark.start_row > range[2] then
    return false
  end
  return opts.conceal_lines ~= nil
    or opts.sign_text ~= nil
    or (opts.conceal ~= nil and mark.start_row == range[2])
    or vim.inspect(opts):find("RenderMarkdownH%d") ~= nil
end

-- Handler for render-markdown's `custom_handlers.markdown`, without those headings' marks.
M.handler = {
  extends = false,
  parse = function(ctx)
    local marks = require("render-markdown.handler.markdown").parse(ctx)
    local rows = M.rows(ctx.root, ctx.buf)
    if #rows == 0 then
      return marks
    end
    return vim.tbl_filter(function(mark)
      return not vim.iter(rows):any(function(range)
        return is_heading_mark(range, mark)
      end)
    end, marks)
  end,
}

-- The highlight group that undoes the heading's treesitter highlight (see after/queries/markdown).
M.highlight = function()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  vim.api.nvim_set_hl(0, "@markup.list.pending.markdown", {
    fg = normal.fg,
    nocombine = true,
  })
end

M.setup = function()
  M.highlight()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("MarkdownPendingItem", { clear = true }),
    callback = M.highlight,
  })
end

return M
