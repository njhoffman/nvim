local setup = function(glimmer)
  local glimmer = require("tiny-glimmer.lib")

  -- Animate on buffer write
  -- vim.api.nvim_create_autocmd("BufWritePost", {
  --   callback = function()
  --     glimmer.cursor_line("pulse", {
  --       max_duration = 300,
  --       from_color = "CursorLine",
  --     })
  --   end,
  -- })

  -- Pulsar effect on cursor movement
  -- local last_line = vim.api.nvim_win_get_cursor(0)[1]
  -- vim.api.nvim_create_autocmd("CursorMoved", {
  --   callback = function()
  --     local current_line = vim.api.nvim_win_get_cursor(0)[1]
  --     if current_line ~= last_line then
  --       glimmer.named_animate_range("current_line", "fade", glimmer.get_line_range(current_line))
  --       last_line = current_line
  --     end
  --   end,
  -- })

  -- Animate when entering insert mode
  vim.api.nvim_create_autocmd("InsertEnter", {
    callback = function()
      glimmer.cursor_line({
        name = "fade",
        settings = {
          max_duration = 300,
          from_color = "#000000",
          -- from_color = "ReactiveCursorLineNr@preset.cursorline.@mode.n",
          to_color = "ReactiveCursorLineNr@preset.cursorline.@mode.i",
        },
      })
    end,
  })

end

return { setup = setup }
