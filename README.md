# Neovim config

[![tests](https://github.com/njhoffman/nvim/actions/workflows/tests.yml/badge.svg)](https://github.com/njhoffman/nvim/actions/workflows/tests.yml)

A personal Neovim configuration in Lua, with plugins managed by [lazy.nvim](https://github.com/folke/lazy.nvim). It is
written for one person's machines: some plugins load from local checkouts in `~/git`, so it won't run elsewhere as is.
It is public to read and borrow from.

## Layout

| Path             | Contents                                                             |
| ---------------- | -------------------------------------------------------------------- |
| `init.lua`       | Entry point                                                          |
| `lua/core/`      | Options, keymaps, commands, autocommands                             |
| `lua/plugins/`   | Plugin list                                                          |
| `lua/configs/`   | Settings, one file per plugin, applied by name                       |
| `lua/modules/`   | Own modules: command runner, log tailing, Unicode search and others  |
| `lua/telescope/` | Custom Telescope extensions                                          |
| `lua/lib/`       | Shared helpers                                                       |
| `docs/`          | [Reference notes](docs/README.md) and [performance](docs/PERFORMANCE.md) |
| `benchmarks/`    | [Startup and rendering benchmarks](benchmarks/README.md)             |

Changes are in the [changelog](CHANGELOG.md).

## Tests

```bash
./scripts/run_tests.sh all
```

`scripts/ci_setup.sh` installs the Neovim release and plugins the tests need on a clean Linux machine; GitHub runs both
on every push to `main`.

## License

The code written for this config is under the [MIT license](LICENSE). The third-party code below keeps its own license.

### Third-party code

These are copies or modified versions, matched to their projects by name and content. Licenses are as GitHub reports
them; "none found" means GitHub detects none, so check the project before reusing that code.

| Here                              | From                                                                                                  | License    |
| --------------------------------- | ----------------------------------------------------------------------------------------------------- | ---------- |
| `lua/action-hints` | [roobert/action-hints.nvim](https://github.com/roobert/action-hints.nvim) | none found |
| `lua/definition-or-references` | [KostkaBrukowa/definition-or-references.nvim](https://github.com/KostkaBrukowa/definition-or-references.nvim) | MIT |
| `lua/early-retirement` | [chrisgrieser/nvim-early-retirement](https://github.com/chrisgrieser/nvim-early-retirement) | MIT |
| `lua/feline` | [famiu/feline.nvim](https://github.com/famiu/feline.nvim) | GPL-3.0 |
| `lua/file_history` | [dawsers/telescope-file-history.nvim](https://github.com/dawsers/telescope-file-history.nvim) | MIT |
| `lua/frecency` | [nvim-telescope/telescope-frecency.nvim](https://github.com/nvim-telescope/telescope-frecency.nvim) | MIT |
| `lua/import` | [miversen33/import.nvim](https://github.com/miversen33/import.nvim) | MIT |
| `lua/lazy` | [folke/lazy.nvim](https://github.com/folke/lazy.nvim) | Apache-2.0 |
| `lua/lib/lodash` | [axmat/lodash.lua](https://github.com/axmat/lodash.lua) | none found (header says MIT) |
| `lua/live-command` | [smjonas/live-command.nvim](https://github.com/smjonas/live-command.nvim) | MIT |
| `lua/mini` | [nvim-mini/mini.nvim](https://github.com/nvim-mini/mini.nvim) | MIT |
| `lua/modules/tmux` | [aserowy/tmux.nvim](https://github.com/aserowy/tmux.nvim) | MIT |
| `lua/modules/unicode` | [chrisbra/unicode.vim](https://github.com/chrisbra/unicode.vim) | none found |
| `lua/NeoComposer` | [ecthelionvi/NeoComposer.nvim](https://github.com/ecthelionvi/NeoComposer.nvim) | MIT |
| `lua/nerdy` | [2KAbhishek/nerdy.nvim](https://github.com/2KAbhishek/nerdy.nvim) | GPL-3.0 |
| `lua/nvim-web-devicons` | [nvim-tree/nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | MIT |
| `lua/profile` | [stevearc/profile.nvim](https://github.com/stevearc/profile.nvim) | MIT |
| `lua/project_nvim` | [ahmedkhalf/project.nvim](https://github.com/ahmedkhalf/project.nvim) | Apache-2.0 |
| `lua/quicknote` | [RutaTang/quicknote.nvim](https://github.com/RutaTang/quicknote.nvim) | none found |
| `lua/reactive` | [rasulomaroff/reactive.nvim](https://github.com/rasulomaroff/reactive.nvim) | Apache-2.0 |
| `lua/recall` | [fnune/recall.nvim](https://github.com/fnune/recall.nvim) | MIT |
| `lua/satellite` | [lewis6991/satellite.nvim](https://github.com/lewis6991/satellite.nvim) | MIT |
| `lua/smoothcursor` | [gen740/SmoothCursor.nvim](https://github.com/gen740/SmoothCursor.nvim) | MIT |
| `lua/smoothie`, `autoload/smoothie` | [psliwka/vim-smoothie](https://github.com/psliwka/vim-smoothie) | MIT |
| `lua/telescope-alternate` | [otavioschwanck/telescope-alternate.nvim](https://github.com/otavioschwanck/telescope-alternate.nvim) | see project |
| `lua/telescope-helpgrep` | [catgoose/telescope-helpgrep.nvim](https://github.com/catgoose/telescope-helpgrep.nvim) | none found |
| `lua/tint` | [levouh/tint.nvim](https://github.com/levouh/tint.nvim) | MIT |
| `lua/treesitter-matchup`, `autoload/matchup` | [andymass/vim-matchup](https://github.com/andymass/vim-matchup) | MIT |
| `lua/u` | [jrop/u.nvim](https://github.com/jrop/u.nvim) | none found |
| `lua/yanky` | [gbprod/yanky.nvim](https://github.com/gbprod/yanky.nvim) | WTFPL |
| `autoload/apathy.vim` | [tpope/vim-apathy](https://github.com/tpope/vim-apathy) | none found |
| `autoload/asterisk.vim` | [haya14busa/vim-asterisk](https://github.com/haya14busa/vim-asterisk) | MIT |
| `autoload/cpbooster.vim` | [searleser97/cpbooster.vim](https://github.com/searleser97/cpbooster.vim) | GPL-3.0 |
| `autoload/dial` | [monaqa/dial.nvim](https://github.com/monaqa/dial.nvim) | MIT |
| `autoload/tablemode` | [dhruvasagar/vim-table-mode](https://github.com/dhruvasagar/vim-table-mode) | none found |
| `plugin/hmts.lua` | [calops/hmts.nvim](https://github.com/calops/hmts.nvim) | MIT |
| `plugin/ingo` | [inkarkat/vim-ingo-library](https://github.com/inkarkat/vim-ingo-library) | none found |
| `plugin/prettyprint.vim` | [thinca/vim-prettyprint](https://github.com/thinca/vim-prettyprint) | zlib (header) |
| `plugin/sayonara.vim` | [mhinz/vim-sayonara](https://github.com/mhinz/vim-sayonara) | MIT |

`lua/telescope/_extensions/` also has changed copies of extensions (`fzf`, `file_history`, `notify`, `what-key`), and most
files in `colors/` and some in `syntax/` and `ftplugin/` come from theme and syntax plugins.
