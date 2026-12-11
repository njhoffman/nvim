-- Loads Telescope after startup: when the cursor first rests, or before the first save.
-- Its extensions record what is opened (frecency, smart_open) and back up what is saved
-- (file_history), so it cannot wait for the first picker.

local M = {}

-- augroups whose BufWinEnter autocommand records an opened file
M.recorders = { "TelescopeFrecency", "TelescopeSmartOpen" }

local load_plugin = function()
  require("lazy").load({ plugins = { "telescope.nvim" } })
end

-- Tell the recorders about the files that were opened before they were there.
local replay = function()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if
      vim.api.nvim_buf_is_loaded(buf)
      and vim.bo[buf].buflisted
      and vim.bo[buf].buftype == ""
      and vim.api.nvim_buf_get_name(buf) ~= ""
    then
      for _, group in ipairs(M.recorders) do
        if vim.fn.exists("#" .. group) == 1 then
          vim.api.nvim_exec_autocmds(
            "BufWinEnter",
            { group = group, buffer = buf, modeline = false }
          )
        end
      end
    end
  end
end

---@param load fun()? loads Telescope
M.setup = function(load)
  local group = vim.api.nvim_create_augroup("TelescopeIdleLoad", { clear = true })
  vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI", "BufWritePre" }, {
    group = group,
    desc = "Load Telescope",
    callback = function()
      vim.api.nvim_del_augroup_by_id(group)
      local load_fn = load or load_plugin
      load_fn()
      replay()
    end,
  })
end

return M
