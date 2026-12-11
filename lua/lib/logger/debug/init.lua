-- Debug logging entry point: log levels, timers, inspect and buffer dumps.

local map = require("lib.mapper").map
local logutils = require("lib.logger.debug.utils")
local log = require("lib.logger.debug.log")
local timer = require("lib.logger.debug.timer")

local M = {}
log:new()
M.log = log.info

M.timer = timer

-- prints directly to stdout
M.inspect_simple = require("lib.logger.debug.parsers.inspect-simple")
M.inspect = require("lib.logger.debug.parsers.inspect")

-- returns string
M.dump = require("lib.logger.debug.parsers.dump")
M.n = require("lib.logger.debug.parsers.dump")

-- returns list of lines
M.traceback = require("lib.logger.debug.parsers.traceback")
M.namespaces = require("lib.logger.debug.parsers.namespaces")

-- shows only on screen notification
M.buf = function(...)
  local msg = ... or {}
  local bufnr = vim.api.nvim_create_buf(true, true)
  -- local tb = logutils.traceback()
  -- print(vim.inspect(debug.getinfo(2)))
  -- { "1:[@/home/nicholas/.config/nvim/lua/logger/utils.lua]:25 -> field:traceback", "2:[@/home/nichola s/.config/nvim/lua/debuglog/init.lua]:105 -> field:dbgbuf", "3:[:lua]:1" }
  -- 3:[:lua]:1  = command line
  vim.api.nvim_set_current_buf(bufnr)
  vim.api.nvim_buf_set_name(bufnr, "inspect-" .. bufnr)
  vim.bo[bufnr].filetype = "lua"
  msg = logutils.make_string(msg)
  local lines = vim.split(msg, "\n")
  vim.api.nvim_buf_set_lines(bufnr, 0, #lines, false, lines)
end

-- shows on-screen notification and debug log
M.dbg = function(...)
  local msg = select(1, ...)
  if select("#", ...) ~= 1 or msg == nil then
    msg = logutils.make_string(...)
  end
  -- local cols = math.floor(vim.opt.columns:get() / 3)
  local currwin = vim.api.nvim_get_current_win()
  -- local currwidth = vim.api.nvim_win_get_width(currwin)

  log.info(msg)
  local notify_msg = logutils.make_string(msg)
  local orig_map = vim.fn.maparg("gF", "n", false, true)
  orig_map = orig_map.lhs and orig_map.desc ~= "open notification in a buffer" and orig_map or nil
  local args = {}
  args.timeout = 5000
  args.render = "minimal"
  args.hide_from_history = true
  args.on_open = function(notify_win)
    local buf = vim.api.nvim_win_get_buf(notify_win)
    vim.bo[buf].filetype = "lua"
    local cb_close = function()
      if vim.api.nvim_win_is_valid(currwin) then
        vim.api.nvim_set_current_win(currwin)
      end
      if vim.api.nvim_win_is_valid(notify_win) then
        vim.api.nvim_win_close(notify_win, true)
      end
      M.buf(msg)
    end

    map("n", "gf", cb_close, { buffer = buf })
    map("n", "gF", cb_close, { desc = "open notification in a buffer" })
  end
  -- gF is only for the notification while it shows
  args.on_close = function()
    pcall(vim.api.nvim_del_keymap, "n", "gF")
    if orig_map then
      pcall(vim.fn.mapset, "n", false, orig_map)
    end
  end

  -- vim.notify(notify_msg, "inspect", args)
  require("notify").notify(notify_msg, "inspect", args)
  return ...
end

return M
