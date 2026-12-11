-- Links to the wiki folders by name. setup() takes one list of folders.
require("kiwi").setup({
  { name = "home", path = vim.env.HOME .. "/zettelkasten" },
  { name = "daily", path = vim.env.HOME .. "/zettelkasten/quicknotes/daily" },
})
