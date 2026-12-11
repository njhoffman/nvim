local keymap = vim.keymap

keymap.set('n', '<localleader>F', ':%!sql-formatter-cli .<CR>', { buffer = true })
keymap.set('n', '<localleader>f', ':normal vip<CR>:!sql-formatter-cli<CR>', { buffer = true })
