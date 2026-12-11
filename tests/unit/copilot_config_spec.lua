-- copilot.lua as the inline suggestion plugin: options, keys and the statusline label.

local root = vim.fn.getcwd()

describe("copilot", function()
  local names = {
    "copilot",
    "copilot.status",
    "copilot.suggestion",
    "copilot_cmp",
    "copilot_cmp.source",
    "lib.mapper",
  }
  local saved, visible, calls, setup

  before_each(function()
    saved, calls, visible = {}, {}, false
    for _, name in ipairs(names) do
      saved[name] = package.loaded[name]
    end
    local function record(name)
      return function()
        table.insert(calls, name)
      end
    end
    package.loaded["copilot"] = {
      setup = function(opts)
        setup = opts
      end,
    }
    package.loaded["copilot.status"] = {
      data = { status = "" },
      register_status_notification_handler = function() end,
    }
    local suggestion = {
      is_visible = function()
        return visible
      end,
    }
    for _, name in ipairs({ "accept", "accept_word", "accept_line", "next", "prev", "dismiss" }) do
      suggestion[name] = record(name)
    end
    package.loaded["copilot.suggestion"] = suggestion
    package.loaded["lib.mapper"] = {
      map = function(mode, lhs, rhs, opts)
        vim.keymap.set(mode, lhs, rhs, { expr = opts.expr, remap = opts.remap })
      end,
    }
    vim.cmd.enew({ bang = true })
  end)

  after_each(function()
    for _, name in ipairs(names) do
      package.loaded[name] = saved[name]
    end
    vim.cmd("imapclear")
    vim.cmd.bwipeout({ bang = true })
  end)

  local function configure()
    dofile(root .. "/lua/configs/copilot-lua.lua")
  end

  it("suggests while typing, in neocodeium's filetypes", function()
    configure()
    assert.is_true(setup.suggestion.enabled)
    assert.is_true(setup.suggestion.auto_trigger)
    for ft, on in pairs({
      markdown = true,
      yaml = true,
      help = false,
      gitcommit = false,
      TelescopePrompt = false,
    }) do
      assert.equal(on, setup.filetypes[ft], ft)
    end
  end)

  it("maps neocodeium's keys", function()
    configure()
    local expected = {
      ["<C-t>"] = "accept",
      ['<M-">'] = "accept",
      ["<M-'>"] = "accept_word",
      ["<M-NL>"] = "next",
      ["<M-n>"] = "next",
      ["<M-S-k>"] = "prev",
      ["<M-P>"] = "prev",
      ["<M-c>"] = "dismiss",
      ["<C-c>"] = "dismiss",
    }
    for lhs, name in pairs(expected) do
      calls = {}
      local map = vim.fn.maparg(lhs, "i", false, true)
      assert.is_function(map.callback, lhs)
      map.callback()
      assert.same({ name }, calls, lhs)
    end
  end)

  it("Tab accepts the line when one is shown, before the completion menu", function()
    local menu, fell_back = false, 0
    saved["cmp"], saved["cmp.config.mapping"] =
      package.loaded["cmp"], package.loaded["cmp.config.mapping"]
    local mapping = setmetatable({}, {
      __call = function(_, fn)
        return fn
      end,
      __index = function()
        return function() end
      end,
    })
    package.loaded["cmp.config.mapping"] = mapping
    package.loaded["cmp"] = {
      visible = function()
        return menu
      end,
      select_next_item = function()
        table.insert(calls, "select_next")
      end,
      SelectBehavior = {},
      ConfirmBehavior = {},
    }
    local ok, keys = pcall(dofile, root .. "/lua/configs/nvim-cmp/keys-main.lua")
    package.loaded["cmp"], package.loaded["cmp.config.mapping"] =
      saved["cmp"], saved["cmp.config.mapping"]
    assert.is_true(ok, keys)

    local mode = vim.fn.mode
    vim.fn.mode = function()
      return "i"
    end
    local function tab(shown, open)
      visible, menu = shown, open
      keys["<Tab>"](function()
        fell_back = fell_back + 1
      end)
    end
    package.loaded["cmp"] = nil
    tab(true, true)
    tab(false, true)
    tab(false, false)
    vim.fn.mode = mode
    package.loaded["cmp"] = saved["cmp"]
    assert.same({ "accept_line", "select_next" }, calls)
    assert.equal(1, fell_back)
  end)

  it("the copilot-cmp check works with a client that needs self", function()
    local source = {}
    package.loaded["copilot_cmp.source"] = source
    package.loaded["copilot_cmp"] = { setup = function() end }
    dofile(root .. "/lua/configs/copilot-cmp.lua")
    local stopped = true
    local client = {
      id = -1,
      is_stopped = function(self)
        return assert(self) and stopped
      end,
    }
    assert.is_false(source.is_available({ client = client }))
    stopped = false
    assert.is_false(source.is_available({ client = client })) -- not attached here
  end)

  it("the statusline label follows the status and the suggestion", function()
    local label = require("utils.copilot_label")
    local status = package.loaded["copilot.status"]
    assert.equal("   ", label.get())
    local get_mode = vim.api.nvim_get_mode
    vim.api.nvim_get_mode = function()
      return { mode = "i" }
    end
    local seen = {}
    for _, state in ipairs({ "Normal", "InProgress", "Error", "Warning" }) do
      status.data = { status = state }
      seen[state] = label.get()
    end
    status.data, visible = { status = "Normal" }, true
    seen.shown = label.get()
    package.loaded["copilot.status"] = nil
    seen.unloaded = label.get()
    vim.api.nvim_get_mode = get_mode
    assert.same({
      Normal = " 0 ",
      InProgress = " * ",
      Error = " ! ",
      Warning = " ! ",
      shown = " 1 ",
      unloaded = "   ",
    }, seen)
  end)
end)
