-- Chooses the alternate file for a buffer from configured pairs and patterns.

local state = require("modules.alt.state")
local utils = require("modules.alt.utils")

-- The other file of a pair, and whether to set it when it is not open. Pairs may be written with ~.
local getAltFile = function(name)
  local same = function(path)
    return vim.fn.fnamemodify(path, ":p") == name
  end
  for _, alt in ipairs(state.alts) do
    if same(alt[1]) then
      return vim.fn.fnamemodify(alt[2], ":p"), alt[3]
    elseif same(alt[2]) then
      return vim.fn.fnamemodify(alt[1], ":p"), alt[3]
    end
  end
end

local clearAltFiles = function(files)
  local removed = {}
  files = type(files) == "string" and { files } or files
  if type(files) ~= "table" then
    removed = vim.deepcopy(state.alts)
    state.alts = {}
    return removed
  end
  for _, file in ipairs(files) do
    for i = #state.alts, 1, -1 do
      local alt = state.alts[i]
      if alt[1] == file or alt[2] == file then
        table.insert(removed, table.remove(state.alts, i))
      end
    end
  end
  return removed
end

local M = {}
function M.assignAltFile(reopen)
  reopen = reopen ~= false
  local curr_file = vim.fn.expand("%:p")
  local alt_file = vim.fn.expand("#:p")
  if curr_file == "" or alt_file == "" then
    utils.notify("No alternate file to assign.", "warn")
    return
  end
  clearAltFiles({ curr_file, alt_file })
  table.insert(state.alts, { curr_file, alt_file, reopen })
  utils.notify(utils.formatPath(curr_file) .. " <-> " .. utils.formatPath(alt_file))
end

function M.selectAltFile()
  local curr_file = vim.fn.expand("%:p")
  local open_files = {}
  for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    table.insert(open_files, utils.formatPath(buf.name))
  end
  vim.ui.select(open_files, { prompt = "Select alternate file" }, function(new_alt)
    if new_alt then
      new_alt = vim.fn.fnamemodify(new_alt, ":p")
      clearAltFiles({ curr_file, new_alt })
      table.insert(state.alts, { curr_file, new_alt })
    end
  end)
end

local logger = require("lib.logger").init("alt")
function M.lookupAltFile(ev)
  if not ev.match or ev.match == "" then
    return
  end
  local altFile, reopen = getAltFile(ev.match)
  if not altFile then
    logger:trace("no match: " .. ev.match)
    return
  end
  local altOpen = false
  for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    altOpen = buf.name == altFile or altOpen
  end
  local msg = "skipping unopened alt: "
    .. utils.formatPath(altFile)
    .. " for: "
    .. utils.formatPath(ev.match)
  if reopen and not altOpen then
    msg = "setting unopened alt: "
      .. utils.formatPath(altFile)
      .. " for: "
      .. utils.formatPath(ev.match)
    vim.fn.setreg("#", vim.fn.bufadd(altFile))
  elseif not reopen and altOpen then
    msg = "setting opened alt: "
      .. utils.formatPath(altFile)
      .. " for: "
      .. utils.formatPath(ev.match)
    vim.fn.setreg("#", vim.fn.bufadd(altFile))
  end
  logger:info(msg)
end

function M.inspectState()
  utils.notify(vim.inspect(state))
end

return M
