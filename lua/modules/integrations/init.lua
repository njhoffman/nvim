-- Keeps other programs in step with this config:
--   :Integrations export <target>  its colors, in that program's format
--   :Integrations keys             a comparison of the Neovim, zsh and tmux keys
--   :Integrations scopes <file>    the scopes of a .tmTheme that the bat export lacks

local M = {}

--- A target module returns { filename = fun(theme), filetype, generate = fun(theme): string[] }
M.targets = { "bat", "fzf", "lazygit", "tmux" }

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

--- Show lines in a split, reusing the buffer and window of an earlier run. Nothing is written to disk.
---@param filename string
---@param filetype string
---@param lines string[]
---@return integer bufnr
function M.show(filename, filetype, lines)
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

---@param target string
---@return integer bufnr
function M.export(target)
  local lines, filename, filetype = M.generate(target)
  return M.show(filename, filetype, lines)
end

function M.keys()
  require("modules.integrations.keymaps").open(function(lines)
    M.show("keys.md", "markdown", lines)
  end)
end

---@param path string a .tmTheme
function M.scopes(path)
  local file = vim.fs.normalize(path)
  local ok, lines = pcall(vim.fn.readfile, file)
  if not ok then
    error("can't read " .. file, 0)
  end
  local map = require("core.commands.colorscheme_export").scope_map
  local report = require("modules.integrations.scopes").report(map, table.concat(lines, "\n"))
  M.show("scopes.lua", "lua", report)
end

--- Words that can follow :Integrations on the command line
---@param lead string
---@param line string
---@return string[]
function M.complete(lead, line)
  local words = vim.split(vim.trim(line:sub(1, #line - #lead)), "%s+")
  if #words == 2 and words[2] == "scopes" then
    return vim.fn.getcompletion(lead, "file")
  end
  local choices = {}
  if #words == 1 then
    choices = { "export", "keys", "scopes" }
  elseif #words == 2 and words[2] == "export" then
    choices = M.targets
  end
  return vim.tbl_filter(function(word)
    return vim.startswith(word, lead)
  end, choices)
end

local function run(cmd)
  local action, arg = unpack(cmd.fargs)
  local with_arg = { export = M.export, scopes = M.scopes }
  if action == "keys" then
    M.keys()
  elseif with_arg[action] and arg then
    local ok, err = pcall(with_arg[action], arg)
    if not ok then
      vim.notify("Integrations: " .. err, vim.log.levels.ERROR)
    end
  else
    local usage = "Usage: :Integrations export <target> | keys | scopes <file>"
    vim.notify(usage, vim.log.levels.ERROR)
  end
end

function M.setup()
  vim.api.nvim_create_user_command("Integrations", run, {
    nargs = "+",
    complete = M.complete,
    desc = "Export colors, compare keys and theme scopes",
  })
end

return M
