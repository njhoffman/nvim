-- Exports this config's look to other programs: :Integrations export <target>

local M = {}

--- A target module returns { filename = fun(theme), filetype, generate = fun(theme): string[] }
M.targets = { "bat", "fzf", "tmux" }

---@param target string
---@param theme? string
---@return string[] lines, string filename, string filetype
function M.generate(target, theme)
  if not vim.tbl_contains(M.targets, target) then
    error(("unknown target '%s' (%s)"):format(target, table.concat(M.targets, ", ")), 0)
  end
  local exporter = require("modules.integrations.targets." .. target)
  theme = theme or vim.g.colors_name or "nvim"
  return exporter.generate(theme), exporter.filename(theme), exporter.filetype
end

--- Open the export for a target in a split. Nothing is written to disk.
---@param target string
---@return integer bufnr
function M.export(target)
  local lines, filename, filetype = M.generate(target)
  local name = "integrations://" .. filename
  local bufnr = vim.fn.bufadd(name)
  vim.fn.bufload(bufnr)
  vim.bo[bufnr].buftype = "nofile"
  vim.bo[bufnr].swapfile = false
  vim.bo[bufnr].modifiable = true
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
  vim.bo[bufnr].filetype = filetype
  local win = vim.fn.bufwinid(bufnr)
  if win ~= -1 then
    vim.api.nvim_set_current_win(win)
  else
    vim.cmd.split()
    vim.api.nvim_win_set_buf(0, bufnr)
  end
  return bufnr
end

--- Words that can follow :Integrations on the command line
---@param lead string
---@param line string
---@return string[]
function M.complete(lead, line)
  local words = vim.split(vim.trim(line:sub(1, #line - #lead)), "%s+")
  local choices = #words <= 1 and { "export" } or words[2] == "export" and #words == 2 and M.targets
  return vim.tbl_filter(function(word)
    return vim.startswith(word, lead)
  end, choices or {})
end

function M.setup()
  vim.api.nvim_create_user_command("Integrations", function(cmd)
    local action, target = unpack(cmd.fargs)
    if action ~= "export" or not target then
      vim.notify("Usage: :Integrations export <target>", vim.log.levels.ERROR)
      return
    end
    local ok, err = pcall(M.export, target)
    if not ok then
      vim.notify("Integrations: " .. err, vim.log.levels.ERROR)
    end
  end, { nargs = "+", complete = M.complete, desc = "Export colors to another program" })
end

return M
