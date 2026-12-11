-- https://github.com/svermeulen/vim-subversive
-- https://github.com/tpope/vim-abolish

local default_values = {
  on_substitute = nil,
  yank_substituted_text = false,
  preserve_cursor_position = false,
  modifiers = nil,
  highlight_substituted_text = {
    enabled = true,
    timer = 500,
  },
  range = {
    prefix = "s",
    prompt_current_text = false,
    confirm = false,
    complete_word = false,
    subject = nil,
    range = nil,
    group_substituted_text = false,
    suffix = "",
    auto_apply = false,
    cursor_position = "end",
  },
  exchange = {
    motion = nil,
    use_esc_to_cancel = true,
    preserve_cursor_position = false,
  },
}
-- ["x]S			Delete [count] lines [into register x] and start insert.  Synonym for "cc" |linewise|.
-- replace:  Siw replaces the current word with "+" register
-- exchange: Sxiw (move) Sxiw (or .)
--           cxw (move) cxw (or .)
--           (visual) X (move) (visual) X

require("substitute").setup({
  -- on_substitute = require("tiny-glimmer.support.substitute").substitute_cb,
  -- on_substitute = require("yanky.integration").substitute(),
  -- highlight_substituted_text = { timer = 400 },
  on_substitute = function(event)
    require("tiny-glimmer.support.substitute").substitute_cb({ register = vim.v.register })
    require("yanky.integration").substitute()(event)
    -- local yanky = require("yanky")
    -- local is_visual = require("substitute.utils").is_visual(event.vmode)
    -- yanky.init_ring("p", event.register, event.count, is_visual)
    -- return require("tiny-glimmer.support.substitute").substitute_cb(event)

    -- require("tiny-glimmer.support.substitute").substitute_cb({ register = vim.v.register })
    -- return require("mini.operators").replace()
  end,
  highlight_substituted_text = {
    enabled = false,
  },
  range = { prefix = "S" },
  yank_substituted_text = false,
  exchange = {
    preserve_cursor_position = false,
  },
})

local function setup_keymaps()
  local sub = require("substitute")
  local subrange = require("substitute.range")
  local subex = require("substitute.exchange")
  local map = require("lib.mapper").map
  local subop = function(...)
    require("reactive").set_opfunc("S")
    sub.operator(...)
  end
  -- :Subs/orig/replace/g
  -- :%S/{,un}nec{ce,ces,e}sar{y,ily}/{}nec{es}sar{}/g

  -- If you always want to reindent text when making a linewise substitution, you can use:
  -- require('substitute').operator({
  --   modifiers = function(state)
  --     if state.vmode == 'line' then
  --       return { 'reindent' }
  --     end
  --   end,
  -- })
  local mods = {} --  { prefix = "S" }
-- modifiers = function(state)
  -- return state.vmode == "char" and { "trim" } or { "linewise" }
  -- end,

  -- stylua: ignore start
  map('n', 'S',   sub.operator,   { noremap = true, desc = ' substitute operator' })
  map("x", "S",   sub.visual,     { noremap = true, desc = " substitute visual"   })
  map("x", "p",   sub.visual,     { noremap = true, desc = " substitute visual"   })
  map("x", "P",   sub.visual,     { noremap = true, desc = " substitute visual"   })
  map("n", "SS",  sub.line,       { noremap = true, desc = " substitute line"     })
  map("n", "S^",  sub.line,       { noremap = true, desc = " substitute line"     })
  map("n", "S$",  sub.eol,        { noremap = true, desc = " substitute eol"      })
  map("n", "Sx",  subex.operator, { noremap = true, desc = " substitute exchange  operator" })
  map("n", "Sxc", subex.cancel,   { noremap = true, desc = " substitute exchange  cancel"   })
  map("n", "Sxl", subex.line,     { noremap = true, desc = " substitute exchange  line"     })
  map("n", "cxc", subex.cancel,   { noremap = true, desc = " substitute exchange  cancel"   })
  map("n", "cxl", subex.line,     { noremap = true, desc = " substitute exchange  line"     })
  map("n", "cx",  subex.operator, { noremap = true, desc = " substitute exchange  operator" })
  map("x", "cx",  subex.visual,   { noremap = true, desc = " substitute exchange  visual"   })

  map("n", "<leader>S", function()
    subrange.operator(mods)
  end, { noremap = true, desc = "  substitute range operator" })

  map("x", "<leader>S", function()
    subrange.visual(mods)
  end, { noremap = true, desc = "  substitute range visual" })

  map("n", "<leader>Sw", function()
    subrange.word(mods)
  end, { noremap = true, desc = "  substitute range word" })
  -- require('substitute.range').operator({ subject = { motion='iw' }, range = { motion = 'ap' } })

end

setup_keymaps()
