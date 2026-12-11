local telescope = require("telescope")
local finders = require("telescope.finders")
local pickers = require("telescope.pickers")
local make_entry = require("telescope.make_entry")
local conf = require("telescope.config").values

local dotfiles_list = function(opts)
  local dir = vim.fs.normalize(opts.path or "~/.config")
  local result = vim.system({ "rg", "--files", "--hidden", dir }, { text = true }):wait()
  return vim.split(result.stdout, "\n", { trimempty = true })
end

local dotfiles = function(opts)
  opts = opts or {}
  local results = dotfiles_list(opts)

  pickers
    .new(opts, {
      prompt_title = "find in dotfiles",
      results_title = "Dotfiles",
      finder = finders.new_table({
        results = results,
        entry_maker = make_entry.gen_from_file(opts),
      }),
      previewer = conf.file_previewer(opts),
      sorter = conf.file_sorter(opts),
    })
    :find()
end

return telescope.register_extension({ exports = { dotfiles = dotfiles } })
