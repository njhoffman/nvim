-- Writes shada on save and moves the file to the front of the oldfiles list.

local logger = require("lib.logger").init("mru")
local recent = require("modules.oldfiles.recent")
local utils = require("modules.oldfiles.utils")

-- | if &bufhidden =~ 'wipe' && &buftype =~ 'nofile' && &buftype =~ hidden | silent! wshada | silent! !~/.shell/scripts/wshada.sh | endif",
-- local shadaEventsViml = { { "BufWrite", "*", [[call ShadaWrite()]] }, { "Signal", "SIGUSR1", [[call ShadaRead()]] } }

local config = {
  shada_events = {
    "BufWritePost",
    -- 'BufRead',
  },
}

vim.api.nvim_create_autocmd(config.shada_events, {
  group = vim.api.nvim_create_augroup("ShaDaEvents", { clear = true }),
  callback = function(args)
    if args.file and #args.file > 0 and utils.file_exists(args.file) then
      local old_count = #vim.v.oldfiles
      vim.cmd("silent! wshada")
      vim.system({ "touch", "-a", "--", args.file })
      recent.add(args.file)
      logger:trace(args.event .. " " .. old_count .. " -> " .. #vim.v.oldfiles .. " " .. args.file)
    end
  end,
})
