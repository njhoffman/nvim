describe("integrations", function()
  local integrations = require("modules.integrations")

  before_each(function()
    vim.api.nvim_set_hl(0, "Normal", { fg = "#111111" })
    vim.api.nvim_set_hl(0, "Visual", { bg = "#222222" })
    vim.api.nvim_set_hl(0, "Search", { fg = "#333333", bg = "#444444" })
    vim.api.nvim_set_hl(0, "TelescopeMatching", { link = "Search" })
    vim.g.colors_name = "sample"
    integrations.setup()
  end)

  after_each(function()
    vim.cmd("silent! %bwipeout!")
    vim.api.nvim_set_hl(0, "TelescopeMatching", {})
  end)

  it("exports fzf colors, following links", function()
    local lines, filename = integrations.generate("fzf")
    assert.are.equal("sample.fzfrc", filename)
    assert.is_true(vim.tbl_contains(lines, "--color=hl:#333333"))
    for i = 2, #lines do
      assert.is_truthy(
        lines[i]:match("^%-%-color=[%w+]+:%-1$") or lines[i]:match("^%-%-color=[%w+]+:#%x+$")
      )
    end
  end)

  it("exports tmux styles", function()
    local lines = integrations.generate("tmux")
    assert.is_true(vim.tbl_contains(lines, "set -g mode-style 'fg=#111111,bg=#222222'"))
    assert.is_true(vim.tbl_contains(lines, "set -g copy-mode-match-style 'fg=#333333,bg=#444444'"))
  end)

  it("exports a lazygit theme", function()
    local text = table.concat((integrations.generate("lazygit")), "\n")
    assert.is_truthy(text:find("gui:\n  theme:\n", 1, true))
    assert.is_truthy(text:find('    selectedLineBgColor:\n      - "#222222"', 1, true))
  end)

  it("exports a bat theme named after the colorscheme", function()
    local lines, filename = integrations.generate("bat")
    assert.are.equal("sample.tmTheme", filename)
    assert.is_truthy(table.concat(lines, "\n"):find("<string>sample</string>", 1, true))
  end)

  it("opens the export in one buffer and window, however often it runs", function()
    vim.cmd("Integrations export fzf")
    local bufnr = vim.api.nvim_get_current_buf()
    local wins = #vim.api.nvim_list_wins()
    assert.are.equal("conf", vim.bo.filetype)
    vim.cmd("Integrations export fzf")
    assert.are.equal(bufnr, vim.api.nvim_get_current_buf())
    assert.are.equal(wins, #vim.api.nvim_list_wins())
  end)

  it("rejects an unknown target without opening a window", function()
    local wins = #vim.api.nvim_list_wins()
    local notify, message = vim.notify, nil
    vim.notify = function(msg)
      message = msg
    end
    vim.cmd("Integrations export nope")
    vim.notify = notify
    assert.is_truthy(message:find("unknown target 'nope'", 1, true))
    assert.are.equal(wins, #vim.api.nvim_list_wins())
  end)

  it("completes the action, then the target", function()
    assert.are.same(
      { "export", "keys", "scopes" },
      vim.fn.getcompletion("Integrations ", "cmdline")
    )
    assert.are.same({ "fzf" }, vim.fn.getcompletion("Integrations export f", "cmdline"))
    assert.are.same({}, vim.fn.getcompletion("Integrations export fzf ", "cmdline"))
  end)
end)
