-- Keeps v:oldfiles current without :rshada!, which would also overwrite this session's registers, marks and history.

local M = {}

--- List `first`, then `rest`, without duplicates.
---@param first string[]
---@param rest string[]
---@return string[]
function M.merge(first, rest)
  local seen, merged = {}, {}
  for _, list in ipairs({ first, rest }) do
    for _, file in ipairs(list) do
      if not seen[file] then
        seen[file] = true
        merged[#merged + 1] = file
      end
    end
  end
  return merged
end

--- Move a file to the front of v:oldfiles.
---@param file string
function M.add(file)
  vim.v.oldfiles = M.merge({ vim.fn.fnamemodify(file, ":p") }, vim.v.oldfiles)
end

--- The shada file of this session, or nil when it uses none.
local shada_file = function()
  if vim.o.shadafile == "NONE" or vim.o.shada == "" then
    return nil
  end
  local path = vim.o.shadafile ~= "" and vim.o.shadafile
    or vim.fn.stdpath("state") .. "/shada/main.shada"
  return vim.uv.fs_stat(path) and path or nil
end

--- Add the files other sessions have written to the shada file, read by a throwaway Neovim.
function M.refresh()
  local path = shada_file()
  if not path then
    return
  end
  local result = vim
    .system({
      vim.v.progpath,
      "--headless",
      "-u",
      "NONE",
      "-i",
      path,
      "-c",
      "lua io.stdout:write(vim.json.encode(vim.v.oldfiles))",
      "-c",
      "set shada= | qall!",
    }, { text = true })
    :wait(1000)
  local ok, files = pcall(vim.json.decode, result.stdout or "")
  if result.code == 0 and ok and type(files) == "table" then
    vim.v.oldfiles = M.merge(files, vim.v.oldfiles)
  end
end

return M
