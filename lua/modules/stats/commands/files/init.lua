-- :Stats files: file counts, lines and sizes of the config and the plugins.

local output = require("modules.stats.output")

-- size, files and lines of a directory without .git, one per line
local script = [[
du -sh "$1" | cut -f1
find "$1" -name .git -prune -o -type f -print | wc -l
find "$1" -name .git -prune -o -type f -print0 | xargs -0 cat | wc -l
]]

local count = function(dir, callback)
  vim.system({ "sh", "-c", script, "sh", dir }, { text = true }, vim.schedule_wrap(callback))
end

local stats = function()
  local dirs = {
    { name = "config", path = vim.fn.stdpath("config") },
    { name = "plugins", path = vim.fn.stdpath("data") .. "/lazy" },
  }
  for _, dir in ipairs(dirs) do
    count(dir.path, function(result)
      local size, files, lines = unpack(vim.split(vim.trim(result.stdout or ""), "%s+"))
      output.notify({
        { "size", size or "?" },
        { "files", files or "?" },
        { "lines", lines or "?" },
      }, "Files: " .. dir.name)
    end)
  end
end

return { stats = stats, stats_track = function() end }
