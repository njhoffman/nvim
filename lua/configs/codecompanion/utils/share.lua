-- Adds files to the last CodeCompanion chat, or to a new one.

local M = {}

---@param paths string[]
---@return integer added
function M.share(paths)
  local codecompanion = require("codecompanion")
  local chat = codecompanion.last_chat() or codecompanion.chat()
  if not chat then
    vim.notify("No CodeCompanion chat", vim.log.levels.ERROR)
    return 0
  end

  local shared = {}
  for _, item in ipairs(chat.context_items or {}) do
    shared[item.path or ""] = true
  end

  local added = 0
  for _, path in ipairs(paths) do
    if not shared[path] then
      chat.context:add({
        id = "<file>" .. vim.fn.fnamemodify(path, ":.") .. "</file>",
        path = path,
        source = "codecompanion.interactions.chat.slash_commands.builtin.file",
        opts = { sync_all = true },
      })
      added = added + 1
    end
  end
  vim.notify(("%d of %d files added to CodeCompanion"):format(added, #paths))
  return added
end

return M
