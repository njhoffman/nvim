-- Pins dependencies of Mason packages whose newest ones break them. Mason installs from scratch on
-- every install and update, so this runs again after each.

local M = {}

--- Package -> commands to run in its directory. A pin can first change files there with `prepare`.
M.pins = {
  -- Crashes with vscode-languageserver-protocol 3.18
  sqlls = {
    prepare = function(dir)
      local file = dir .. "/package.json"
      local package = vim.json.decode(table.concat(vim.fn.readfile(file), "\n"))
      package.overrides =
        { ["sql-language-server"] = { ["vscode-languageserver-protocol"] = "3.16.0" } }
      vim.fn.writefile(vim.split(vim.json.encode(package, { indent = "  " }), "\n"), file)
    end,
    command = { "npm", "install", "--no-audit", "--no-fund" },
  },
  -- Doesn't start with pygls 2
  ["cmake-language-server"] = {
    command = { "venv/bin/python", "-m", "pip", "install", "--quiet", "pygls<2" },
  },
}

--- npm ignores new overrides for what is already installed
local function clean_npm(dir)
  vim.fs.rm(dir .. "/node_modules", { recursive = true, force = true })
  vim.fs.rm(dir .. "/package-lock.json", { force = true })
end

---@param name string
---@param dir string the package's install directory
---@param done? fun(ok: boolean)
function M.apply(name, dir, done)
  local pin = M.pins[name]
  if not pin then
    return
  end
  local function finish(ok, err)
    if not ok then
      local message = ("mason_pins: could not pin a dependency of %s: %s"):format(name, err)
      vim.notify(message, vim.log.levels.ERROR)
    end
    if done then
      done(ok)
    end
  end
  if pin.prepare then
    local ok, err = pcall(pin.prepare, dir)
    if not ok then
      return finish(false, err)
    end
  end
  if pin.command[1] == "npm" then
    clean_npm(dir)
  end
  local command = vim.deepcopy(pin.command)
  if vim.startswith(command[1], "venv/") then
    command[1] = dir .. "/" .. command[1]
  end
  local result
  local ok, job = pcall(vim.system, command, { cwd = dir, text = true }, function(out)
    result = out
    vim.schedule(function()
      finish(out.code == 0, vim.trim(out.stderr or ""))
    end)
  end)
  if not ok then
    return finish(false, job)
  end
  -- A headless :MasonInstall quits as soon as the install is done
  if #vim.api.nvim_list_uis() == 0 then
    vim.wait(120000, function()
      return result ~= nil
    end, 100)
  end
end

function M.setup()
  require("mason-registry"):on("package:install:success", function(package)
    local function run()
      M.apply(package.name, package:get_install_path())
    end
    -- Not scheduled otherwise: a headless :MasonInstall could quit first
    if vim.in_fast_event() then
      vim.schedule(run)
    else
      run()
    end
  end)
end

return M
