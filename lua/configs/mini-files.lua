local ai_assistant = {}

ai_assistant.list_file_paths = function(path)
  local stat = vim.uv.fs_stat(path)

  if stat == nil then
    return print("Path does not exist")
  end

  if stat.type == "directory" then
    local paths = {}
    for item in vim.fs.dir(path, { depth = 1 }) do
      local item_path = vim.fs.joinpath(path, item)
      local item_stat = vim.uv.fs_stat(item_path)
      if item_stat ~= nil and item_stat.type == "file" then
        paths[#paths + 1] = item_path
      end
    end
    return paths
  end

  if stat.type == "file" then
    return { path }
  end

  return {}
end

local add_path_to_codecompanion_chat = function()
  local entry = MiniFiles.get_fs_entry()
  local path = entry and entry.path
  if path == nil then
    return vim.notify("Cursor is not on valid entry")
  end

  local file_paths = ai_assistant.list_file_paths(path)

  if #file_paths == 0 then
    return print("No files found")
  end

  require("configs.codecompanion.utils.share").share(file_paths)
end

local cfg = {
  options = {
    use_as_default_explorer = false,
  },
  mappings = {
    close = "<M-{>",
    -- close = 'q',
    go_in = "",
    -- go_in = 'l',
    go_in_plus = "L",
    go_out = "",
    -- go_out = 'h',
    go_out_plus = "H",
    reset = "<esc>",
    -- reset = '<BS>',
    -- reveal_cwd = '@',
    -- show_help = '<M-C-_>',
    show_help = "<M-/>",
    -- synchronize = '=',
    -- trim_left = '<',
    -- trim_right = '>',
  },
}

local minifiles_toggle = function()
  if not MiniFiles.close() then
    MiniFiles.open()
  end
end

vim.api.nvim_create_user_command(
  "MiniFiles",
  minifiles_toggle,
  { desc = "toggle minifiles file manager" }
)

vim.api.nvim_create_autocmd("User", {
  pattern = "MiniFilesBufferCreate",
  callback = function(args)
    local b = args.data.buf_id
    require("lib.mapper").map(
      "n",
      "ga",
      add_path_to_codecompanion_chat,
      { buffer = b, desc = "Add to CodeCompanion" }
    )
  end,
})

-- --stylua: ignore start
-- buf_map('n', mappings.close,       MiniFiles.close,       'Close')
-- buf_map('n', mappings.go_in,       go_in_with_count,      'Go in entry')
-- buf_map('n', mappings.go_in_plus,  go_in_plus,            'Go in entry plus')
-- buf_map('n', mappings.go_out,      go_out_with_count,     'Go out of directory')
-- buf_map('n', mappings.go_out_plus, go_out_plus,           'Go out of directory plus')
-- buf_map('n', mappings.reset,       MiniFiles.reset,       'Reset')
-- buf_map('n', mappings.reveal_cwd,  MiniFiles.reveal_cwd,  'Reveal cwd')
-- buf_map('n', mappings.show_help,   MiniFiles.show_help,   'Show Help')
-- buf_map('n', mappings.synchronize, MiniFiles.synchronize, 'Synchronize')
-- buf_map('n', mappings.trim_left,   MiniFiles.trim_left,   'Trim branch left')
-- buf_map('n', mappings.trim_right,  MiniFiles.trim_right,  'Trim branch right')
--

require("mini.files").setup(cfg)
