
--
-- " Include macros in completion
-- setlocal complete+=d
--
-- " Set include pattern
-- setlocal include=^\\s*#\\s*include
--
-- " Include headers on UNIX
-- if has('unix')
--   setlocal path+=/usr/include
-- endif
-- vim.opt_local.commentstring = '//%s'
-- let b:undo_ftplugin .= '|setlocal complete< include< path<'

vim.opt_local.autoindent = true
vim.opt_local.smartindent = true
vim.opt_local.shiftwidth = 2
vim.opt_local.softtabstop = 2
vim.opt_local.tabstop = 2
vim.opt_local.expandtab = true
