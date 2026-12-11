-- :Silence: message routes against the real noice router and filters
vim.opt.rtp:append(vim.fn.expand("~/git/noice.nvim"))
vim.opt.rtp:append(vim.fn.stdpath("data") .. "/lazy/nui.nvim")

local Config = require("noice.config")
local Message = require("noice.message")
local Router = require("noice.message.router")

-- The first route matching a message decides, as in Router.update
local function first_route(message)
  for _, route in ipairs(Router._routes) do
    if message:is(route.filter) then
      return route
    end
  end
end

local function skipped(event, kind)
  local route = first_route(Message(event, kind))
  return route ~= nil and route.opts.skip == true
end

describe("silence", function()
  local silence, saved_notify, saved_plugin, saved_setup, setup_calls, sentinel

  before_each(function()
    saved_notify = vim.notify
    vim.notify = function() end
    saved_plugin = package.loaded["notify"]
    package.loaded["notify"] = {
      pending = function()
        return 0
      end,
      history = function()
        return {}
      end,
      dismiss = function() end,
      setup = function() end,
    }

    Config.setup({})
    -- Stands in for the routes the config installs: matches everything, as the catch-all defaults do
    Router._routes = {}
    sentinel = { filter = {}, opts = {} }
    table.insert(Router._routes, sentinel)

    setup_calls = 0
    local noice = require("noice")
    saved_setup = noice.setup
    noice.setup = function()
      setup_calls = setup_calls + 1
    end

    package.loaded["core.commands.silence"] = nil
    silence = require("core.commands.silence")
  end)

  after_each(function()
    vim.notify = saved_notify
    package.loaded["notify"] = saved_plugin
    require("noice").setup = saved_setup
    Router._routes = {}
  end)

  it("skips messages and notifications ahead of existing routes", function()
    silence.silence_start()
    assert.is_true(skipped("msg_show", ""))
    assert.is_true(skipped("msg_show", "emsg"))
    assert.is_true(skipped("notify", "info"))
  end)

  it("keeps blocking prompts visible", function()
    silence.silence_start()
    for _, kind in ipairs({ "confirm", "confirm_sub", "number_prompt", "return_prompt" }) do
      assert.is_false(skipped("msg_show", kind))
    end
  end)

  it("leaves the cmdline alone", function()
    silence.silence_start()
    assert.is_false(skipped("cmdline", nil))
  end)

  it("restores the routes on stop", function()
    silence.silence_start()
    assert.equal(2, #Router._routes)
    silence.silence_stop()
    assert.equal(1, #Router._routes)
    assert.equal(sentinel, Router._routes[1])
    assert.is_false(skipped("msg_show", ""))
  end)

  it("toggles back and forth without collecting routes", function()
    silence.silence_toggle()
    silence.silence_toggle()
    silence.silence_toggle()
    assert.equal(2, #Router._routes)
    silence.silence_toggle()
    assert.equal(1, #Router._routes)
  end)

  describe("history", function()
    local Manager = require("noice.message.manager")
    local notes

    -- A gap in the ids is what made `#_history` report 0
    local function routed_messages()
      for _, content in ipairs({ "one", "skipped", "two", "three" }) do
        local m = Message("msg_show", "echo")
        m:set(content)
        Manager.add(m)
        Manager.clear({ message = m })
        if content == "skipped" then
          Manager.remove(m)
        end
      end
    end

    before_each(function()
      Manager._messages = {}
      Manager._history = {}
      notes = {}
      vim.notify = function(msg)
        notes[#notes + 1] = msg
      end
    end)

    it("flush reports the real count and empties the history", function()
      routed_messages()
      silence.flush_noice()
      assert.equal("Flushed 3 noice history entries", notes[1])
      assert.equal(0, require("noice").api.history.count())
    end)

    it("start reports the real count and empties the history", function()
      routed_messages()
      silence.silence_start()
      assert.truthy(notes[1]:find("noice: 3", 1, true))
      assert.equal(0, require("noice").api.history.count())
    end)

    it("is reached only through the public API", function()
      for _, path in ipairs({
        "lua/bars/components/misc_stats.lua",
        "lua/configs/feline/provider-misc-stats.lua",
        "lua/configs/lualine/providers.lua",
        "lua/configs/windline/providers.lua",
        "lua/core/commands/silence.lua",
      }) do
        local text = table.concat(vim.fn.readfile(path), "\n")
        assert.is_nil(text:find("._history", 1, true), path)
      end
    end)
  end)

  it("restarts every language server in every buffer it had", function()
    local get_clients, start = vim.lsp.get_clients, vim.lsp.start
    local one, two = vim.api.nvim_create_buf(true, false), vim.api.nvim_create_buf(true, false)
    local config, stopped, started = { name = "fake" }, 0, {}
    vim.lsp.get_clients = function()
      return {
        {
          config = config,
          attached_buffers = { [one] = true, [two] = true },
          stop = function()
            stopped = stopped + 1
          end,
        },
      }
    end
    vim.lsp.start = function(cfg, opts)
      assert.equal(config, cfg)
      started[opts.bufnr] = true
    end
    silence.silence_start()
    silence.silence_stop()
    vim.wait(50)
    vim.lsp.get_clients, vim.lsp.start = get_clients, start
    assert.equal(1, stopped)
    assert.are.same({ [one] = true, [two] = true }, started)
  end)

  it("never calls noice.setup, which would reset the user's options", function()
    silence.silence_start()
    silence.silence_stop()
    assert.equal(0, setup_calls)
  end)
end)
