-- ! For some reason declaring this dependency overrides telescope.nvim setup in lazyvim core
-- dependencies = { "nvim-telescope/telescope.nvim" },
-- change_directory_command: The vim command used to change to the new worktree directory. Set this to tcd if you want to only change the pwd for the current vim Tab.
-- update_on_change: Updates the current buffer to point to the new work tree if the file is found in the new project. Otherwise, the following command will be run.
-- update_on_change_command: The vim command to run during the update_on_change event. Note, that this command will only be run when the current file is not found in the new worktree. This option defaults to e . which opens the root directory of the new worktree.
-- clearjumps_on_change: Every time you switch branches, your jumplist will be cleared so that you don't accidentally go backward to a different branch and edit the wrong files.
-- autopush: When creating a new worktree, it will push the branch to the upstream then perform a git rebase
require("git-worktree").setup({})
