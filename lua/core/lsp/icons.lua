-- stylua: ignore start

    -- -- return diagnostics
    --   { '', guifg = bg },
    -- --            █                 █  

local icons = {
  diagnostics = {
    error = { '', ''}, -- '✎    󰒡  󰀧 󰀨 󰗖󰚽 󰀩 󰝧  󰀪 󰀥 󰀦 󰅗 󰅘 󰅙 󰅚 󰅛 󰅜 󰅝
    warn  = { '', '󰀪'}, --     
    info  = { '', ''}, --     󰌵 󰌶    󰋽 󰌵  󰛩 󰛨 󰌶 󰛩  󰙎 󰌵
    hint  = { '󰌵', ''}, --  󰋼  󰗖󰅾  󰆄 󰆅 󰠗 󰆆 󰆇     
  },
  lsp = {
    Array         = {"󰅪 ", " "},
    Boolean       = {"◩ ", " "},
    Class         = {" ", "󰌗 ", "󰠱 "},
    Color         = {" ", "󰏘 "},
    Constant      = {"󰏿 ", " ", "󰞂 ", "󰐀 ", '󰇽 ', " "},
    Copilot       = ' ',
    Comment =      {' ', '󰅺 ',  ' ',' ' , ' '  ,' ' ,' '  },
    Constructor   = {" ", " ", "⌘ ", " ", " "},
    Default       = {" "},
    Enum          = {" ", "󰕘", " ", "了"},
    EnumMember    = {" ", " "},
    Error         = ' ',
    Event         = {" ", " ", "󱦅 "},
    Field         = {" ", " ", "󰜢 "},
    File          = {" ", "󰈔 ", "󰈙 "},
    Folder        = {" ", "󰉋 "},
    Function      = {"󰊕 ", " ", " "},
    Interface     = {" ", "󰕘", "󰜰 ", " "},
    Key           = {" ", "󰌋 ", "󰔌", "󰌆 "},
    Keyword       = {" ", "󰌋 ", "󰔌", "󰌆 "},
    KeywordReturn = {'󰌑' },
    Macro         = {"󰉨 "},
    Method        = {" ", " ", "󰆧 ", " "},
    Module        = {" ", " ", "󰏓 ", ' '},
    Namespace     = {" ", "󰌗 "},
    Null          = {"󰟢 ", " "},
    Number        = {"󰎠 ", " "},
    Object        = {"󰅩 ", " "},
    Operator      = {"󰆕 ", " ", "󰃬 "},
    Package       = {" ", " "},
    Property      = {" ", " ", " ", "󰖷", "󰜢 "},
    Reference     = {"󰈇 ", ' ', "󰈝 ", " "},
    Regex         = {'󰑑 '},
    Repeat        = {' '},
    Snippet       = {" ", "󰅱 ", " ", " "},
    String        = {"󰀬 ", " "},
    Struct        = {" ", " ", "󰟦 ", "󰌗 ", '󰙅 ', " "},
    Text          = {'󰉿 ', " ", " ", " ", "󰊄 "},
    TypeParameter = {" ", "󰊄 ", " "},
    Unit          = {" ", " ", "󰑭", ' '},
    Value         = {" ", "󰎠 "},
    Variable      = {" ", "󰆧 ", " ", "󰈜 ", "󰀫 "},
  },
  git = {
    git           = "󰊢",
    added         = "",
    branch        = "",
    changed       = "",
    conflict      = "",
    deleted       = "",
    ignored       = "◌",
    renamed       = "➜",
    staged        = "✓",
    unstaged      = "✗",
    untracked     = "★",
  },
  action = {
    buffer_close = "󰅖",
    paste        = "󰅌",
    search       = "",
    tab_close    = "󰅙",
  }
}

icons.lsp_numbers = {
  [1] = icons.lsp.File,
  [2] = icons.lsp.Module,
  [3] = icons.lsp.Namespace,
  [4] = icons.lsp.Package,
  [5] = icons.lsp.Class,
  [6] = icons.lsp.Method,
  [7] = icons.lsp.Property,
  [8] = icons.lsp.Field,
  [9] = icons.lsp.Constructor,
  [10] = icons.lsp.Enum,
  [11] = icons.lsp.Interface,
  [12] = icons.lsp.Function,
  [13] = icons.lsp.Variable,
  [14] = icons.lsp.Constant,
  [15] = icons.lsp.String,
  [16] = icons.lsp.Number,
  [17] = icons.lsp.Boolean,
  [18] = icons.lsp.Array,
  [19] = icons.lsp.Object,
  [20] = icons.lsp.Key,
  [21] = icons.lsp.Null,
  [22] = icons.lsp.Member,
  [23] = icons.lsp.Struct,
  [24] = icons.lsp.Event,
  [25] = icons.lsp.Operator,
  [26] = icons.lsp.Parameter,
  [255] = icons.lsp.Macro,
}

local get_icons = function(set, idx)
  idx = idx or 1
  -- vim.dbglog(set)
  set = type(set) == 'string' and { set } or set
  local icon_set = set and vim.tbl_get(icons, unpack(set)) or icons.lsp
  return vim.tbl_map(function(icon)
    return type(icon) == 'table' and icon[idx] or icon
  end, icon_set)
end

return {
  icons = icons,
  get_icons = get_icons
}
