local sources = require("dbee.sources")
local url = vim.uv.fs_realpath(vim.fn.stdpath("data") .. "/llm-history.sqlite")

local list = {
  sources.EnvSource:new("DBEE_CONNECTIONS"),
  sources.FileSource:new(vim.fn.stdpath("cache") .. "/dbee/persistence.json"),
}
if url then
  table.insert(
    list,
    1,
    sources.MemorySource:new({
      -- the id is only mandatory if you edit a file by hand, and must stay unique
      { id = "llm-history", name = "LLM History", type = "sqlite", url = url },
    })
  )
end

require("dbee").setup({ sources = list })
