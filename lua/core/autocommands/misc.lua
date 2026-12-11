-- Assorted autocommands: window title, write hooks, quick-close and filetype tweaks.

-- Outside tmux the title ends in a zero-width space, the mark tmux puts on its
-- own title (~/.config/tmux/conf.d/display.conf): xremap then leaves Ctrl+hjkl
-- to this terminal, and navigate.lua hands them to i3 at the last split.
local XREMAP_MARK = "\226\128\139"

local set_window_title = function()
  local path = vim.split(vim.fn.getcwd(), "/", {})
  local mark = os.getenv("TMUX") and "" or XREMAP_MARK
  vim.opt.titlestring = [[%{v:progname}: ]]
    .. vim.fn.join({ path[#path - 1], path[#path] }, "/")
    .. mark
  vim.opt.title = true
end

vim.api.nvim_create_autocmd({ "DirChanged", "VimEnter" }, {
  group = vim.api.nvim_create_augroup("UpdateDirectory", { clear = true }),
  callback = function()
    local scope = vim.v.event.scope
    if scope == nil or scope == "global" then
      set_window_title()
    end
  end,
})

-- Backup files
local backupdir = vim.fn.expand("$HOME") .. "/.local/share/nvim/backup"
vim.fn.mkdir(backupdir, "p")
vim.opt.backupdir = backupdir .. "//"
vim.opt.backup = true
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("VimBackup", { clear = true }),
  desc = "Add timestamp to backup extension",
  pattern = "*",
  callback = function()
    vim.opt.backupext = "-" .. vim.fn.strftime("%Y%m%d%H%M")
  end,
})
require("modules.save_backups").setup(backupdir)

-- M.diag_error = function()
--   return #diag.get(0, { severity = diag.severity.ERROR }) ~= 0
-- end

-- close some filetypes with q or <esc>
local map = require("lib.mapper").map

local quick_close = function(event)
  -- vim.bo[event.buf].buflisted = false
  map("n", "q", "<cmd>q<cr>", { buffer = event.buf, desc = "Close window" })
  map("n", "<esc>", "<cmd>q<cr>", { buffer = event.buf, desc = "Close window" })
end

-- close some filetypes with q or ctrl-shift-esc
local long_close = function(event)
  map("n", "q", "<cmd>q<cr>", { buffer = event.buf, desc = "Close window" })
  map("n", "<M-{>", "<cmd>q<cr>", { buffer = event.buf, desc = "Close window" })
end

local winclose_group = vim.api.nvim_create_augroup("WinClose_q", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = winclose_group,
  pattern = {
    "NvimTree",
    "PlenaryTestPopup",
    "checkhealth",
    "fugitive",
    "lspinfo",
    -- "man",
    "noice",
    "startuptime",
    -- "",
  },
  callback = quick_close,
})

vim.api.nvim_create_autocmd("FileType", {
  group = winclose_group,
  pattern = {
    "Mundo",
    "MundoDiff",
    "dashboard",
    "help",
    "neo-tree",
    "qf",
    "query",
    "spectre_panel",
    "tablegen",
    "tsplayground",
  },
  callback = long_close,
})

-- close some buftypes with q or esc
vim.api.nvim_create_autocmd({ "BufEnter" }, {
  group = winclose_group,
  callback = function(event)
    local buftype = vim.api.nvim_get_option_value("buftype", { buf = event.buf })
    local wintype = vim.fn.win_gettype(vim.fn.bufwinid(event.buf))
    local filetype = vim.api.nvim_get_option_value("filetype", { buf = event.buf })

    if buftype == "nofile" and wintype == "popup" then
      quick_close(event)
      -- elseif filetype == "" then
      --   quick_close(event)
    end
  end,
})

-- Auto create dir when saving a file, in case some intermediate directory does not exist
-- vim.api.nvim_create_autocmd({ "BufWritePre" }, {
--   group = augroup("auto_create_dir"),
--   callback = function(event)
--     local file = vim.loop.fs_realpath(event.match) or event.match
--     vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
--   end,
-- })

local get_winsize = function(win)
  win.ft = vim.api.nvim_get_option_value("filetype", { buf = win.bufnr })
  return {
    win = win,
    height = vim.api.nvim_win_get_height(win.winid),
    width = vim.api.nvim_win_get_width(win.winid),
  }
end

local get_splits = function(currwin)
  local dirmap = { left = "h", right = "l", down = "j", up = "k" }
  local splits = {}
  for name, dir in pairs(dirmap) do
    if vim.fn.winnr(dir) ~= currwin.winnr then
      splits[name] = get_winsize(currwin)
    end
  end
  return splits
end

local get_windiff = function(curr, last)
  return {
    cols = math.floor(curr.width - last.width),
    rows = math.floor(curr.height - last.height),
    hpct = math.floor((curr.height - last.height) / last.height * 100) / 100,
    wpct = math.floor((curr.width - last.width) / last.width * 100) / 100,
  }
end

local get_windiffs = function(curr, last)
  local windiffs = get_windiff(curr, last)
  windiffs.splits = {}
  for name, split in pairs(curr.splits) do
    local last_split = last and last.splits and last.splits[name]
    if
      vim.fn.empty(split) == 0
      and vim.fn.empty(split.height) == 0
      and vim.fn.empty(split.width) == 0
      and vim.fn.empty(last_split) == 0
    then
      windiffs.splits[name] = get_windiff(split, last_split)
    end
  end
  return windiffs
end

local resize_splits = function(windiffs)
  if windiffs and vim.fn.empty(windiffs.splits) == 0 then
    vim.dbglog("resizing splits", windiffs)
  else
    vim.dbglog("skipping splits", windiffs)
  end
end

-- resize splits if window got resized
local last_winsize = { height = 0, width = 0, splits = {} }

vim.api.nvim_create_autocmd({ "VimResized" }, {
  group = vim.api.nvim_create_augroup("resize_splits", { clear = true }),
  callback = function(ev)
    local currwin = {
      bufnr = ev.buf,
      winnr = vim.fn.bufwinnr(ev.buf),
      winid = vim.fn.bufwinid(ev.buf),
    }
    local winsize = get_winsize(currwin)
    if last_winsize.height > 0 and last_winsize.width > 0 then
      winsize.splits = get_splits(currwin)
      local windiffs = get_windiffs(winsize, last_winsize)
      -- resize_splits(windiffs)
    end
    last_winsize = winsize
  end,
})

vim.api.nvim_create_autocmd({ "FocusGained", "CursorHold" }, {
  group = vim.api.nvim_create_augroup("buffer_changes", { clear = true }),
  callback = function()
    -- if regular buffer to update then
    if vim.bo.filetype ~= "" and vim.bo.buftype == "" then
      -- check if the file has been changed outside of nvim
      vim.cmd("checktime")
    end
  end,
})

-- #{?pane_in_mode,#[fg=white#,bg=red],#[fg=red#,bg=white]}#W .

vim.cmd([[
  command! SqlVis silent !tmux display-popup -b rounded -S 'fg=\#2255AA' -T '' -E -h 70\% -w90\% "psql --csv postgres://spadash:spadash@localhost/spadash --file=%:p | /bin/zsh -c 'vd -f csv --color-default=\"8 on black\" '"
]])
