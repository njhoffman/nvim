local keymaps = require("modules.integrations.keymaps")

describe("integrations keymaps", function()
  it("reads zsh keys", function()
    local keys = keymaps.parse_zsh({
      'bindkey "^P" history-beginning-search-backward',
      'bindkey -M viins "^[d" _close-shell',
      'bindkey "^[^L" forward-word',
      'bindkey "^@" fzf-tab-complete',
      [[bindkey "^\\\\" list-files-dynamic]],
      'bindkey "^X^F" fzf-last-word-widget',
      'bindkey "^[[A" up-line-or-history',
      'bindkey "a" self-insert',
    })
    assert.are.equal("history-beginning-search-backward", keys["<C-P>"])
    assert.are.equal("_close-shell", keys["<M-d>"])
    assert.are.equal("forward-word", keys[keymaps.normalize("<M-C-L>")])
    assert.are.equal("fzf-tab-complete", keys[keymaps.normalize("<C-Space>")])
    assert.are.equal("list-files-dynamic", keys[keymaps.normalize("<C-Bslash>")])
    assert.are.equal(5, vim.tbl_count(keys))
  end)

  it("tells which tmux keys reach Neovim", function()
    local keys = keymaps.parse_tmux({
      'bind-key -r -T root M-h if-shell -F "#{@pane-is-vim}" "send-keys M-h" { resize-pane -L }',
      "bind-key -T root C-Tab next-window",
      'bind-key -T root M-r if-shell "check" { send-keys M-r } { split-window }',
      "bind-key -T root C-BTab previous-window",
      "bind-key -T root MouseDown1Pane select-pane",
    })
    assert.are.equal("always", keys["<M-h>"].reach)
    assert.are.equal("never", keys["<C-Tab>"].reach)
    assert.are.equal("sometimes", keys["<M-r>"].reach)
    assert.are.equal("never", keys[keymaps.normalize("<C-S-Tab>")].reach)
    assert.are.equal(4, vim.tbl_count(keys))
  end)

  it("reports taken keys, mismatched actions and shared keys", function()
    local report = table.concat(
      keymaps.report(
        {
          ["<C-P>"] = "find files in project",
          ["<C-Tab>"] = "focus the next window",
          ["<M-x>"] = "other",
        },
        { ["<C-P>"] = "history-up", ["<C-T>"] = "fzf-file-widget" },
        { ["<C-Tab>"] = { command = "next-window", reach = "never" } }
      ),
      "\n"
    )
    assert.is_truthy(
      report:find("| `<C-Tab>` | never | focus the next window | next-window |", 1, true)
    )
    assert.is_truthy(
      report:find(
        "| Find files | `<C-P>` | zsh | `<C-T>` | `<C-P>` is taken by history-up in zsh |",
        1,
        true
      )
    )
    assert.is_truthy(report:find("| `<C-P>` | find files in project | history-up |", 1, true))
  end)

  it("writes a snippet for a free key and comments out a taken one", function()
    assert.are.equal("bindkey '^[,' menu", keymaps.snippet("zsh", "<M-,>", "menu", nil))
    assert.are.equal("bindkey '^@' menu", keymaps.snippet("zsh", "<C-Space>", "menu", nil))
    assert.are.equal(
      "# taken by other: bindkey '^U' menu",
      keymaps.snippet("zsh", "<C-U>", "menu", "other")
    )
    assert.are.equal(
      "bind -n 'M-,' if-shell -F '#{@pane-is-vim}' { send-keys 'M-,' } { next-window }",
      keymaps.snippet("tmux", "<M-,>", "next-window", nil)
    )
    assert.is_nil(keymaps.snippet("zsh", ",<Space>", "menu", nil))
    assert.is_nil(keymaps.snippet("zsh", "<M-F12>", "menu", nil))
  end)

  it("suggests a free key before a taken one", function()
    local report = table.concat(
      keymaps.report(
        { ["<M-,>"] = "find pickers", ["<M-.>"] = "find pickers" },
        { ["<M-,>"] = "other", ["<C-G>"] = "fzx-menu-popup-widget" },
        nil
      ),
      "\n"
    )
    assert.is_truthy(
      report:find("```zsh\n# Menu of pickers\nbindkey '^[.' fzx-menu-popup-widget\n```", 1, true)
    )
  end)

  it("says what it could not ask", function()
    local report = table.concat(keymaps.report({}, nil, nil), "\n")
    assert.is_truthy(report:find("zsh didn't answer.", 1, true))
    assert.is_truthy(report:find("Not running in tmux.", 1, true))
  end)

  it("gives up on a shell that does not answer", function()
    local done, result = false, "unset"
    keymaps.zsh_keys(function(keys)
      done, result = true, keys
    end, { cmd = { "sleep", "20" }, wait = 10 })
    vim.wait(3000, function()
      return done
    end)
    assert.is_true(done)
    assert.is_nil(result)
  end)
end)
