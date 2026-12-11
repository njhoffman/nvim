-- default config
require("genghis").setup({
  -- default is ` "trash" ` on Mac/Windows, and `{ "gio", "trash" }` on Linux
  icons = {
    chmodx = "󰒃",
    copyFile = "󱉥",
    copyPath = "󰅍",
    duplicate = "",
    file = "󰈔",
    move = "󰪹",
    new = "󰝒",
    nextFile = "󰖽",
    prevFile = "󰖿",
    rename = "󰑕",
    trash = "󰩹",
  },
  fileOperations = {
    trashCmd = "trash",
  },
  navigation = {
    ignoreExt = { "png", "svg", "webp", "jpg", "jpeg", "gif", "pdf", "zip" },
  },
  successNotifications = true,
})
-- .createNewFile: Create a new file.
-- .duplicateFile: Duplicate the current file.
-- .moveSelectionToNewFile: Prompts for a new file name and moves the current selection to that new file. (Note that this is a Visual Line mode command, the selection is moved linewise.)
-- .renameFile: Rename the current file.
-- .moveAndRenameFile: Move and Rename the current file. Keeps the old name if the new path ends with /. Works like the Unix mv command.
-- .moveToFolderInCwd: Move the current file to an existing folder in the current working directory.
-- .copyFilename: Copy the file name.
-- .copyFilepath: Copy the absolute file path.
-- .copyFilepathWithTilde: Copy the absolute file path, replacing the home directory with ~.
-- .copyRelativePath: Copy the relative file path.
-- .copyDirectoryPath: Copy the absolute directory path.
-- .copyRelativeDirectoryPath: Copy the relative directory path.
-- .chmodx: Makes current file executable. Equivalent to chmod +x.
-- .trashFile: Move the current file to the trash location.
local cmd_abbr = require("utils.core").cmdAbbr
cmd_abbr("File", "Genghis")
cmd_abbr("F", "Genghis")
cmd_abbr("Chmodx", "Genghis chmodx")
cmd_abbr("NewFile", "Genghis createNewFile")
cmd_abbr("RenameFile", "Genghis moveAndRename")
cmd_abbr("Fdupe", "Genghis duplicateFile")
cmd_abbr("Fnew", "Genghis createNewFile")
cmd_abbr("Fren", "Genghis moveAndRename")
cmd_abbr("Fdel", "Genghis trashFile")
