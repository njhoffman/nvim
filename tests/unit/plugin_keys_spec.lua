-- Keys that two plugins once fought over
describe("plugin keys", function()
  local function read(path)
    return table.concat(vim.fn.readfile(vim.fn.getcwd() .. "/lua/" .. path), "\n")
  end

  it("leave <leader>m to multicursor", function()
    assert.is_nil(read("plugins/_core.lua"):find('"<leader>m', 1, true))
  end)

  it("leave [s and ]s to spelling, and <leader>< to iswap", function()
    local iswap = read("configs/iswap.lua")
    assert.is_nil(iswap:find('"[s"', 1, true))
    assert.is_nil(iswap:find('"]s"', 1, true))
    assert.is_truthy(read("configs/sort.lua"):find("motion = false", 1, true))
    assert.is_nil(read("configs/snacks/init.lua"):find('"<leader><"', 1, true))
  end)

  it("give no <leader>G key to both git and a REPL", function()
    local taken = {}
    for _, key in read("core/commands/termints/git.lua"):gmatch('\nmap_(git)%("(.)"') do
      taken[key] = true
    end
    assert.is_true(taken.p)
    for key in read("core/commands/termints/repl.lua"):gmatch('\nmap_repl%("(.)"') do
      assert.is_nil(taken[key], key)
    end
  end)
end)
