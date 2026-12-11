-- Compares the Neovim, zsh and tmux keys: :Integrations keys

local M = {}

--- The same action in each program: Lua patterns for Neovim's descriptions, zsh's widgets and tmux's
--- commands, lowercase. Leave a program out when it has no such action.
M.actions = {
  { "Find files", nvim = { "find files" }, zsh = { "fzf%-file", "list%-files%-dynamic" } },
  { "List files in detail", nvim = { "file manager" }, zsh = { "list%-files%-long$" } },
  { "Menu of pickers", nvim = { "find pickers" }, zsh = { "fzx%-menu" }, tmux = { "fzx%-popup" } },
  { "Frecent files", nvim = { "frecency" }, zsh = { "frecency" } },
  { "Projects", nvim = { "find projects" }, zsh = { "telescope projects", "fzx%-go" } },
  {
    "Command history",
    nvim = { "command window", "command history" },
    zsh = { "history%-widget" },
  },
  { "Clipboard history", nvim = { "yank history" }, tmux = { "clipd history" } },
  { "Close", nvim = { "close buffer/window", "quick exit" }, zsh = { "_close%-shell" } },
  { "Next window", nvim = { "focus the next window" }, tmux = { "next%-window" } },
  { "Previous window", nvim = { "focus the prev window" }, tmux = { "previous%-window" } },
}

--- One spelling per key, whichever program it came from
---@param key string in Neovim notation
---@return string
function M.normalize(key)
  return vim.fn.keytrans(vim.keycode(key))
end

--- `bindkey -L` lines
---@param lines string[]
---@return table<string, string> what each key does
function M.parse_zsh(lines)
  local keys = {}
  for _, line in ipairs(lines) do
    local seq, target = line:match('^bindkey%s+.-"(.-)"%s+(%S.*)$')
    if seq and target ~= "self-insert" then
      -- Escaped twice: for the shell's quotes and for bindkey
      seq = seq:gsub("\\(.)", "%1"):gsub("\\(.)", "%1")
      local rest = seq:match("^%^%[(.+)$")
      local meta = rest and "M-" or ""
      rest = rest or seq
      local ctrl, char = rest:match("^(%^?)(.)$")
      -- A longer sequence is a special key or a chord; a plain character is not a shortcut
      if char and (meta ~= "" or ctrl ~= "") then
        char = ctrl ~= "" and char == "@" and "Space" or char
        keys[M.normalize(("<%s%s%s>"):format(meta, ctrl ~= "" and "C-" or "", char))] = target
      end
    end
  end
  return keys
end

--- `tmux list-keys -T root` lines, without the mouse
---@param lines string[]
---@return table<string, {command: string, reach: "always"|"sometimes"|"never"}> reach: whether Neovim gets the key
function M.parse_tmux(lines)
  local keys = {}
  for _, line in ipairs(lines) do
    local raw, command = line:match("^bind%-key%s+.-%-T root%s+(%S+)%s+(.+)$")
    if raw and not raw:find("Mouse") and not raw:find("Click") and not raw:find("Wheel") then
      local name = raw:gsub('"', ""):gsub("\\(.)", "%1")
      local reach = "never"
      if command:find("@pane-is-vim", 1, true) then
        reach = "always"
      elseif command:find("send-keys " .. raw, 1, true) then
        reach = "sometimes"
      end
      local key = M.normalize(("<%s>"):format((name:gsub("BTab", "S-Tab"))))
      keys[key] = { command = command, reach = reach }
    end
  end
  return keys
end

---@return table<string, string> normal mode keys, to their description
function M.nvim_keys()
  local keys = {}
  for _, map in ipairs(vim.api.nvim_get_keymap("n")) do
    local what = vim.trim(map.desc or map.rhs or "")
    keys[M.normalize(map.lhs)] = what ~= "" and what or "(no description)"
  end
  return keys
end

---@param keys table<string, string>
---@param patterns string[]
---@return string[]
local function keys_doing(keys, patterns)
  local found = {}
  for key, what in vim.spairs(keys) do
    for _, pattern in ipairs(patterns) do
      if what:lower():find(pattern) then
        table.insert(found, key)
        break
      end
    end
  end
  return found
end

---@param lines string[]
---@param header string[]
---@param rows string[][]
local function add_table(lines, header, rows)
  if #rows == 0 then
    vim.list_extend(lines, { "None.", "" })
    return
  end
  local function row(cells)
    cells = vim.tbl_map(function(cell)
      return (cell:gsub("%s+", " "):gsub("|", "\\|"))
    end, cells)
    table.insert(lines, "| " .. table.concat(cells, " | ") .. " |")
  end
  row(header)
  row(vim.tbl_map(function()
    return "---"
  end, header))
  vim.tbl_map(row, rows)
  table.insert(lines, "")
end

local function list(keys)
  return #keys == 0 and "-" or "`" .. table.concat(keys, "` `") .. "`"
end

---@param nvim table<string, string>
---@param zsh table<string, string>|nil nil when zsh could not be asked
---@param tmux table<string, table>|nil nil outside tmux
---@return string[] markdown
function M.report(nvim, zsh, tmux)
  local lines = { "# Keys in Neovim, zsh and tmux", "" }
  local tmux_commands = vim.tbl_map(function(entry)
    return entry.command
  end, tmux or {})

  vim.list_extend(lines, { "## Neovim keys that tmux takes", "" })
  if tmux then
    vim.list_extend(
      lines,
      { "`never`: Neovim doesn't get the key. `sometimes`: tmux decides by the program.", "" }
    )
    local rows = {}
    for key, entry in vim.spairs(tmux) do
      if nvim[key] and entry.reach ~= "always" then
        table.insert(rows, { "`" .. key .. "`", entry.reach, nvim[key], entry.command:sub(1, 60) })
      end
    end
    add_table(lines, { "Key", "Reaches Neovim", "In Neovim", "In tmux" }, rows)
  else
    vim.list_extend(lines, { "Not running in tmux.", "" })
  end

  vim.list_extend(lines, { "## Same action, different keys", "" })
  local rows = {}
  for _, action in ipairs(M.actions) do
    local in_nvim = keys_doing(nvim, action.nvim)
    for _, other in ipairs({ { "zsh", zsh }, { "tmux", tmux and tmux_commands } }) do
      local name, keys = other[1], other[2]
      if action[name] and keys then
        local theirs = keys_doing(keys, action[name])
        local shared = vim.tbl_filter(function(key)
          return vim.tbl_contains(theirs, key)
        end, in_nvim)
        if #shared == 0 and #in_nvim > 0 and #theirs > 0 then
          local key = vim.iter(in_nvim):find(function(lhs)
            return vim.startswith(lhs, "<")
          end) or in_nvim[1]
          local advice = keys[key] and ("`%s` is taken by %s"):format(key, keys[key]:sub(1, 40))
            or ("`%s` is free"):format(key)
          table.insert(
            rows,
            { action[1], list(in_nvim), name, list(theirs), advice .. " in " .. name }
          )
        end
      end
    end
  end
  add_table(lines, { "Action", "Neovim", "Program", "Its keys", "To match Neovim" }, rows)

  vim.list_extend(lines, { "## Same key in Neovim and zsh", "" })
  if zsh then
    rows = {}
    for key, what in vim.spairs(nvim) do
      if zsh[key] then
        table.insert(rows, { "`" .. key .. "`", what, zsh[key] })
      end
    end
    add_table(lines, { "Key", "In Neovim", "In zsh" }, rows)
  else
    vim.list_extend(lines, { "zsh didn't answer.", "" })
  end
  table.remove(lines)
  return lines
end

--- The keys of a real prompt: plugins bind most of theirs after it appears, so `zsh -c` misses them.
--- The shell saves no history.
---@param done fun(keys: table<string, string>|nil)
---@param opts? { cmd?: string[], wait?: integer } wait: ms before asking
function M.zsh_keys(done, opts)
  opts = opts or {}
  local file = vim.fn.tempname()
  local ok, job = pcall(vim.fn.jobstart, opts.cmd or { "zsh", "-i" }, {
    pty = true,
    env = { SHELL_HISTORY = "off", HISTFILE = "", TMUX = "", TMUX_PANE = "" },
  })
  if not ok or job <= 0 then
    done(nil)
    return
  end
  local function finish()
    vim.fn.jobstop(job)
    local read, lines = pcall(vim.fn.readfile, file)
    vim.fn.delete(file)
    local keys = read and M.parse_zsh(lines) or {}
    done(next(keys) and keys or nil)
  end
  vim.defer_fn(function()
    pcall(vim.fn.chansend, job, (" bindkey -L -M viins > %s\r"):format(vim.fn.shellescape(file)))
    vim.defer_fn(finish, 1000)
  end, opts.wait or 5000)
end

---@return table<string, table>|nil
function M.tmux_keys()
  if not vim.env.TMUX or vim.fn.executable("tmux") == 0 then
    return nil
  end
  local result = vim.system({ "tmux", "list-keys", "-T", "root" }, { text = true }):wait(2000)
  return result.code == 0 and M.parse_tmux(vim.split(result.stdout, "\n")) or nil
end

---@param show fun(lines: string[])
function M.open(show)
  vim.notify("Integrations: asking zsh for its keys, about 6 seconds")
  M.zsh_keys(function(zsh)
    show(M.report(M.nvim_keys(), zsh, M.tmux_keys()))
  end)
end

return M
