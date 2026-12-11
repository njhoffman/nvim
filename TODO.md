# TODO

Open work on this config, grouped by project. Each completed item is released (see CLAUDE.md "Versioning and
releases"); related items can be combined into one release. Counts were measured on 2026-10-19 against NVIM
v0.13.0-dev-1915; re-measure before starting an item. Specs and reference notes live in [docs/](docs/README.md).

Items: `- [ ] **Title.** (pN) [category] summary`, with details on indented lines. Priority is (p1) high, (p2) normal or
(p3) low; categories are bug, feature, refactor, docs, test, chore and perf. `(due YYYY-MM-DD)` adds a deadline.
`/todo`, `/todo-pop` and `todo-status` (`~/.shell/scripts`) read this file.

Reviewed: 2026-12-11

## 3. Simplify folder structure and config setup

- [ ] **Shadowed plugin modules.** (p1) [bug] These `lua/` directories have the same module name as an installed plugin,
      so whichever comes first on the runtimepath wins and plugin updates silently diverge: `nvim-web-devicons`, `mini`,
      `telescope`, `yanky`, `frecency`, `file_history`, `import`, `helpview`, `nerdy`, `reactive`, `baleia`, `bars`,
      `lazy`, `u`, `utils` (collides with `text-case.nvim`). Options for each: upstream the change, use a fork in the
      spec (as done for telescope and hover.nvim), or rename the local module. The vendored `plenary` copy went to the
      backup in v0.23.0. v0.46.0 removed the copies that matched their plugin (`fzf_lib`, the `helpgrep` extension).
      Compared 2026-12-11, the rest, all different from the plugin:
      - Done in v0.47.0: `frecency`, `u` and the `frecency_new` extension, which nothing called, moved to the backup;
        `import`, which is `vim.import`, renamed to `modules/importer`, so `:Telescope import` works.
      - Done in v0.48.0: the old copy `:Telescope frecency` ran, `_extensions/frecency/`, moved to the backup; the
        plugin's runs now.
      - Done in v0.50.0: `treesitter-matchup` (with `autoload/matchup` and `plugin/matchup.vim`), `file_history`,
        `telescope-helpgrep`, `nerdy`, `lazy/help.lua` and the `fzf` extension, which were older versions.
      - Left, with changes of our own: `nvim-web-devicons` (removing it lets nvim-material-icon change the icons),
        `yanky` (date, project and file of each yank), `lazy/view/config.lua` (keys), `mini/surround`, and the
        `notify` and `what-key` extensions.
      - Not shadowing anything: `bars`, `reactive`, `helpview`, `utils` and the other Telescope extensions only share a
        folder name.
- [x] **Standard layout for `lua/`.** (p2) [refactor] 83 top-level `lua/` entries. Group them along common Neovim config
      practice: `lua/core/` (globals, options, keymaps, commands, autocommands), `lua/plugins/` (specs), `lua/configs/`
      (plugin config), `lua/modules/` (own plugins-in-progress such as runner, stats, tracker, watcher, tail, unicode,
      glyph-guard, registers, quicknote, tmux). Move content between files where a module is split oddly. Candidates for
      extraction into their own repos (like hover.nvim) live in modules/.
      Done in v0.25.0-v0.27.0: `core/` (plus `lsp/`), `modules/` (17 modules and `markdown/`), `lib/` (logger, mapper,
      lodash, helpers); 81 -> 49 top-level entries. Left in place on purpose: vendored copies and shadowing modules
      (see "Shadowed plugin modules") and the orphans in project 2.
- [x] **Overlapping option files.** (p2) [refactor] `config.lua`, `settings.lua`, `user-options.lua`, `vim-options.lua`
      and `helpers.lua`: merge them into one options module plus utils
      Done: `config.lua` and `settings.lua` were unused and went to the backup (v0.25.0); the other two are
      `core/options/{user,vim}.lua` behind `core.options`; `helpers.lua` is `lib/helpers.lua` (v0.27.0).
- [x] **Local plugins require config modules.** (p3) [refactor] (done 2026-12-11 11:16) `~/git/convey.nvim` requires `mapper`
      (`lua/convey/init.lua:64`, `views/status.lua:455`) and `~/git/what-key.nvim` requires `logger`
      (`lua/what-key/logger/init.lua:10`), both modules of this config, now `lib.mapper` / `lib.logger`.
      convey (v0.3.2), hover (v0.1.0) and what-key (v0.3.1) now work without either module. The
      `package.preload` aliases in `core/globals/init.lua` stay: without them hover and what-key log nothing, and
      the plugins' keys drop out of `:KeymapsTree`.
- [x] **Two loaders.** (p2) [refactor] (done 2026-12-11 07:41) Clarify `loader.lua` + `loader/` against the `init.lua` -> `vim.import()` chain,
      or document why both exist
- [ ] **Competing implementations.** (p2) [refactor] Pick one per role:
  - statusline: bars (active), feline, lualine, heirline-example
  - dashboard: alpha (active), `configs/startup.lua`, snacks dashboard (disabled); replaced by project 4
  - pickers: telescope and snacks. The old note said to migrate telescope mappings to Snacks; project 6 now makes
    telescope win on conflicts. Decide which one owns picker keys.
- [x] **Root clutter.** (p3) [chore] (done 2026-12-11 07:51) `unicode_table.txt`, `glyphs.json` (also `lua/glyphs.json`), `pnpm-lock.yaml`,
      `pyproject.toml`, `directives.lua`, `matchup.lua`; plus `parser/` + `parsers/` + `tree-sitter-spidercode/` for one
      parser. `plugin_udpates.txt` (the 2026-10-19 `:Lazy update` log, 7 failed builds) moved to
      `~/.local/backup/nvim/` on 2026-11-27.
- [x] **Lint/format configs.** (p3) [chore] (done 2026-12-11 07:41) `.luacheckrc`, `selene.toml`, `.lua-format`, `.stylua.toml`: keep StyLua
      plus one linter
- [x] **Update CLAUDE.md architecture.** (p3) [docs] Rewrite "Core Architecture" after the restructure; its init.lua
      load order and "Custom Modules" still list `devbox` and `hover`, which no longer exist under `lua/`
      Done in v0.27.0 for the new layout; revisit after "Two loaders" and "Shadowed plugin modules".

## 4. Custom dashboard

Replace alpha-nvim with an in-repo module; the draft spec is `docs/specs/dashboard.md`. Resolve these before
implementing.

- [ ] **Header art.** (p2) [feature] Keep `big_header`, or make new art?
- [ ] **Session source.** (p2) [feature] `loader_session` only, or also `persisted`/`resession` if installed?
- [ ] **Actions and keys.** (p2) [feature] Final list of actions and their keys
- [ ] **Non-git project info.** (p2) [feature] Should project info show for non-git directories?

## 5. Additional suggestions

- [x] **Track `lazy-lock.json`.** (p1) [chore] Tracked from v0.16.1 so each tag pinned its plugin versions; v0.37.0
      stopped tracking it (gitignored), and v0.51.0 tracks it again. Tags from v0.37.0 to v0.50.1 pin no versions.
- [x] **CI.** (p2) [chore] (done 2026-12-11 08:53) Add a GitHub Actions workflow that runs `scripts/run_tests.sh all` and `stylua --check` on
      push and tags, with a pinned nvim nightly so upstream breakage like the `nvim_get_commands()` change shows up as a
      CI failure instead of a local surprise. Runs the tests on pushes to main with Neovim 0.13.0, in
      `.github/workflows/tests.yml`. No StyLua check: 238 differences and 16 files it can't parse, mostly third-party.
- [x] **Faster coverage.** (p3) [perf] (done 2026-12-11 07:41) Spec files run in parallel since v0.20.0 (unit coverage run 14 min -> 4.6 min),
      so the wall time is now the slowest spec under the pure-Lua hook: `unicode_search_spec` (263 s) and
      `deprecated_api_spec` (250 s); the next is 16 s. `deprecated_api_spec` scans files as text and covers nothing in
      `lua/`, so it could run without coverage; for the other, build cluacov against LuaJIT or trim the spec's data.
- [x] **Coverage targets.** (p3) [test] (done 2026-12-11 07:51) Add tests for the least-covered modules that tests already load:
      `project_nvim/root.lua` (8.6%), `components/diagnostics.lua` (12.8%), `utils/core.lua` (13.9%).
- [x] **`scripts/run_tests.sh` cleanup.** (p3) [chore] Rewritten in v0.20.0 without `set -e`; each runner checks the
      exit status directly.
- [x] **Commit only report summaries.** (p2) [chore] Since v0.20.1 only `.reports/<timestamp>/summary.md` is tracked;
      the raw data is gitignored and stays local for deltas. 108 raw files (21 MB) were untracked; their blobs stay in
      history.
- [x] **report.sh hides why tests failed.** (p2) [bug] Since v0.20.0 a failed run moves the report to
      `.reports/failed/<timestamp>/` (with `tests.log`), prints failing tests and `Timeout:` lines, and shows each
      spec file's result live (`progress:` lines, `TEST_TIMEOUT` per file).
- [x] **Startup budget.** (p3) [perf] Startup and per-filetype render times are recorded with every release by
      `benchmarks/run` (via `scripts/report.sh X.Y.Z`), against the average of the previous 10 releases and a low-load
      baseline; table in `docs/PERFORMANCE.md`.
- [x] **Record a benchmark baseline.** (p2) [chore] Recorded 2026-11-02 at load 0.95 (10 sessions, v0.20.1): startup
      ready 1062 ms, settled 6460 ms, Markdown render 313-353 ms. Repeat after Neovim upgrades.
- [x] **mcphub's `curl` makes every session allocate more the longer it runs.** (p1) [bug] Measured 2026-11-05. `connect_sse`
      in `mcphub/hub.lua:1210` starts `curl` without `--silent`, so its progress meter goes to stderr once a second using
      `\r`. Plenary strips the `\r`, never sees a newline and appends to one string forever (`plenary/job.lua:309`),
      copying all of it on every update. A 48 h session held a 13.6 MB line and made 18 MB/s of Lua garbage; a 77 h one
      made 33 MB/s and peaked at 6.1 GB RSS. Fresh sessions look fine, so benchmarks cannot see it. `--silent` removes the
      stderr output and the events still arrive. Fixed in v0.31.8 with a local fork, `~/git/mcphub.nvim`. Running sessions need a restart to pick it up.
- [ ] **Report the mcphub bug upstream.** (p2) [chore] The fork with the `--silent` fix is published; open an issue or PR on
      `ravitemer/mcphub.nvim`.
- [x] **Startup notifications hold "settled" at 6 s.** (p1) [perf] The main loop is idle from about 1.2 s, then about 130
      screen flushes (one per 36 ms) run until 6.2 s, all notification animation. Sources: the chain in
      `core/autocommands/startup.lua:10` (`:Tip` at +2 s, "Loaded in" at +4 s) and NeoCodeium's "Server started"
      (`silent = false` in `configs/neocodeium.lua`). In 7 sessions per step, removing the chain took settled from about
      6400 to 3400 ms, and also silencing NeoCodeium took it to 1800 ms. Decide whether the tip stays: it could show on
      demand or without animating. Do this first: until it is done, "settled" cannot show any other improvement.
      Done in v0.32.0: `:Tip` is on demand, NeoCodeium is silent and the load time shows through `core/load_time.lua` with `animate = false`.
- [x] **The completion and LSP stacks load at startup through five separate triggers.** (p1) [perf] Removing them together,
      plus the `utils.helptags` item below, gave these medians over 9 alternating sessions per config (notification
      changes included): ready 1137 -> 697 ms, settled 6490 -> 1745 ms, RSS 125 -> 76 MiB, plugins loaded 276 -> 210. The
      cost moves rather than disappears: first file open 386 -> 961 ms, first render 659 -> 1159 ms, first insert 39 ->
      159 ms, once per session. Starting with a file on the command line may get less of the gain; untested. Decide if
      that trade is wanted. All five must go, since each loads the stack alone: `autoload/matchup/matchparen.vim:511`
      (`pcall(require, "cmp")` loads what it checks for, before the first screen; use `package.loaded`), `codecompanion`
      and `avante` on `VeryLazy` (`plugins/main.lua:474`, `:505`, avante depends on `nvim-cmp`), `nvim-navbuddy`
      (`plugins/lsp.lua:89`), and `mcphub` (`plugins/main.lua:496`, whose avante extension requires avante). The test
      used `cmd` triggers; check the keymaps and `nvim-cmp` sources that reference these plugins.
      Done in v0.32.0, with Navbuddy on `LspAttach` and `cmd` so it still attaches to the first server.
- [x] **Telescope and its 64 plugins load at startup.** (p1) [perf] (done 2026-12-11 07:41) 125-188 ms, the largest cost left after the item above.
      Removing `lazy = false` (`plugins/main.lua:769`) is not enough, since eager requires still load it. Found so far:
      `modules/devdocs2/init.lua:8`, `modules/devdocs2/config/defaults.lua:8`, and
      `configs/definition-or-references/telescope.lua:1`; each fix exposed the next, so sweep for all of them. The saving
      is not measured. Keymaps already go through `configs.telescope.launcher`, which should make loading on first use
      possible.
- [x] **`utils.helptags` scans help tags when required.** (p1) [perf] 41-79 ms before the first screen:
      `utils/helptags.lua:96` runs `get_help_tags()` at module level and `core/commands/help.lua:3` requires it at
      startup. Require it inside the commands that use it.
      Done in v0.32.0: nothing used the require, so it is gone.
- [x] **Tests write to the real Neovim data dir.** (p2) [test] Plenary specs run with the user's `stdpath("data")`, so
      `lib.logger` appends to `~/.local/share/nvim/nvim.log`: 1,750 `git: get_repo failed` warnings by 2026-11-27, in
      bursts of exactly 45 per run of `gitops_spec` (its scratch repo has no gitsigns), burying real entries.
      `logger_spec` also leaves `nvim-test_*.log` files there. Set `XDG_DATA_HOME` / `XDG_STATE_HOME` /
      `XDG_CACHE_HOME` to a temp dir in `scripts/run_tests.sh` (as the smoke test does), keeping the plugin dir
      reachable through `minimal_init.lua`.
      Done in v0.38.2: unit and integration Neovims get a temp `NVIM_TEST_HOME` with `nvim/lazy` linked to the real
      plugin dir; `tests/unit/test_isolation_spec.lua` checks it.
- [x] **StyLua is not checked at release.** (p3) [chore] (done 2026-12-11 07:09) v0.37.1 left `lua/core/autocommands/misc.lua` unformatted
      (`stylua --check` diffs it), and nothing between editing and tagging catches that. Have `scripts/release.sh` run
      `stylua --check` on the staged own-code Lua files (`lua/core`, `lua/lib`, `lua/modules`, `tests`) and refuse on a
      diff, skipping the files listed in "Consistent comments, style and structure" that StyLua cannot parse.
- [x] **Untested modules.** (p3) [test] (done 2026-12-11 07:41) 10 of the 17 `lua/modules/` entries have no spec: `alt`, `devdocs2`, `oldfiles`,
      `runner`, `sidebar`, `stats`, `tail`, `tracker`, `undo` and `format_cmdline`. Start with the ones loaded at startup
      (`runner`, `stats`, `tracker`, `tail`, `oldfiles`, `alt`, `sidebar`, `format_cmdline`); a load-and-setup spec per
      module catches most breakage from plugin or Neovim updates.
- [x] **Hardcoded home paths.** (p3) [chore] (done 2026-12-11 07:19) 22 files under `lua/` hardcode `/home/nicholas` (e.g. `tail/utils.lua`,
      `configs/kiwi.lua`, `configs/copilot-lua.lua`, `project_nvim/root.lua`, the telescope fork `dir` in
      `plugins/main.lua`). Use `vim.env.HOME` / `vim.fn.expand("~")`; the old `~/.asdf/shims/node` path no longer
      exists.
- [x] **Health check.** (p3) [feature] (done 2026-12-11 07:14) Add `lua/health/config.lua` for `:checkhealth config`: failed configs from
      `utils.lazy.state`, missing external tools, shadowed modules.
- [ ] **nvim-hlslens lens templating.** (p3) [feature] Template the lens virtual text with default / near / nearest
      modes and rename the HlSearch groups, in the `~/git/nvim-hlslens` fork. Draft in
      `docs/reference/hlslens-templating.md`.
- [x] **Coverage cannot find luacov.** (p2) [test] (added 2026-12-10) (done 2026-12-10 21:55) `tests/minimal_init.lua:29` adds only
      `/usr/local/share/lua/5.1` to `package.path`, but luacov is in `~/.luarocks/share/lua/5.1`. Coverage runs collect
      nothing and bats test 22 in `tests/scripts/run_tests.bats` fails. Add the `~/.luarocks` tree to the path.
- [x] **Startup and file opening are slower than the 2026-11-06 baseline.** (p3) [perf] (added 2026-12-10) (done 2026-12-11 06:48) Mostly not
      a slowdown: that baseline came from the other computer (this checkout was cloned 2026-11-14, and the Neovim
      version and plugin size in `benchmarks/history.tsv` differ). Compare with the 0.39.1 baseline from this machine:
      ready 695 ms, settled 1081 ms. The real regression, NeoCodeium, was removed in v0.39.0. Close this once the
      history records the host (project 16).
- [x] **Every plugin load rescans the runtimepath.** (p2) [perf] (added 2026-12-11) (done 2026-12-11 04:38) Fixed for lazy.nvim in
      v0.39.1 (`lua/utils/lazy/rtp.lua`): startup ready about 750 -> 700 ms. Neovim's own `vim.loader` also rescans after
      each change; that code is built in and was left alone.

## 6. Bugs

- [x] **satellite freezes large Markdown buffers.** (p1) [bug] `lua/satellite/util.lua` measured the bar with
      `nvim_win_text_height`, which ran the treesitter highlighter (with injections) over the whole buffer. It now uses
      its fold-aware row count (`use_text_height = false`), with the fold row offset fixed. Render: large.md 5058 -> 423
      ms, code.md 3007 -> 574 ms, medium.md 1136 -> 436 ms, small.md 645 -> 386 ms (v0.17.1).
- [x] **action-hints code action range crash.** (p1) [bug] Visual selections touching an empty line passed column -1 to
      `vim.lsp.util.make_given_range_params`, so `vim.range.mark` threw "index out of range" from a scheduled callback.
      `range_from_selection` in `lua/action-hints/providers/codeactions.lua` now uses `getregionpos()` and clamps
      columns.
- [ ] **Reopening a deleted buffer with Ctrl-O.** (p1) [bug] After deleting a buffer, `<C-o>` to jump back gives "buffer
      not found", and when the file does reopen it is missing from the tabline. Not reproduced headless (full config;
      `:bdelete`, `QuickClose`, `BufferDelete`, `BufferClose`, then `<C-o>`): the file reopens listed and in barbar.
      `<C-o>` / `<C-i>` belong to convey.nvim (`~/git/convey.nvim`, `keepjumps buffer N`), which shadows `jump_scroll`
      in `lua/core/commands/scroll.lua`. Since v0.16.3, `lua/modules/jumpguard` lists a deleted file buffer again when it's entered
      and appends each return (and each failed `jump_scroll`) to `~/.local/state/nvim/jumpguard.log` with the jumplist,
      the deletion and the last messages. Next occurrence: read that log, then fix the cause. Read 2026-12-11: one
      entry here and one on charon, both normal returns without an error.
- [x] **Snacks overrides telescope keymaps.** (p1) [bug] `lua/core/lsp/keymaps.lua` bound buffer-local `<C-t>` / `<M-T>` to
      Snacks diagnostics pickers on LSP attach, shadowing the global telescope `<C-t>`. They now open telescope
      diagnostics (buffer / workspace), covered by `tests/unit/lsp_keymaps_spec.lua` (v0.16.2). `<C-S-t>` has no
      mapping.
- [x] **prettierd formatters are no-ops.** (p1) [bug] The `prettierd` override and its `_js`/`_toml`/`_vue`/
      `_packagejson` variants in `lua/configs/conform.lua` passed no file, so nothing was formatted. They're removed in
      v0.20.2: conform's built-in `prettierd` formats css, html, json, yaml, js/ts, vue, Markdown and the rest; toml is
      left to taplo, and width/plugins come from prettier configs (`tests/unit/conform_config_spec.lua`).
- [x] **gitops `get_repo` warns on every buffer without gitsigns.** (p2) [bug] `modules/gitops/utils/init.lua:27`
      logs `get_repo failed: { bufnr, "Key not found: gitsigns_status_dict" }` at warn level whenever the buffer has no
      `gitsigns_status_dict`: non-git files, scratch and picker buffers, or before gitsigns attaches. Every caller
      already handles the empty result, but then runs git in the cwd instead of the buffer's repo. Fall back to
      `vim.fs.root(bufnr, ".git")` / `git rev-parse` when gitsigns has no data, and log at debug level.
      Done in v0.38.3: falls back to the repo of the buffer's file (the cwd for unnamed and non-file buffers),
      reading `.git` and worktree `gitdir:` files from disk; `tests/unit/gitops_get_repo_spec.lua`.
- [x] **neovim-tips writes into the config dir.** (p3) [bug] (done 2026-12-11 07:14) Loading `saxon1964/neovim-tips` creates
      `neovim_tips/user_tips.md` in `~/.config/nvim` (seen in the smoke test). Set its `user_file` option to a path
      under `stdpath("data")`.
- [x] **action-hints errors are not contained.** (p3) [bug] (done 2026-12-11 07:09) `throttle` in `lua/action-hints/utils.lua` wraps `pcall`
      around `vim.schedule_wrap(...)`, which only schedules the callback; errors inside a provider still surface on
      every cursor move. `pcall` the provider inside the scheduled function and log failures once.
- [ ] **nvim.run errors in a non-interactive shell.** (p3) [bug] `nvim` is an alias for the zsh function `nvim.run`,
      so even `nvim --version` from a script or Claude Code's shell printed `mkdir: cannot create directory '/saved'`
      and `'/restart'`, bfs errors on those paths and `Failed to --listen: permission denied: "/nvim_15_@23_cerus"`.
      Its session and socket helpers build paths from a variable that is empty there. Not this repo's code: the fix
      belongs in the shell config, guarding the empty prefix.
- [x] **Most gitops pickers error.** (p2) [bug] v0.31.1: 8 of the 14 `:Telescope gitops <picker>` exports failed when
      called, and bare `:Telescope gitops` had no export. `modules.gitops.mappings` now includes `mappings/actions.lua`,
      `utils.git` has `get_repo`, `base_branch` returns one value, and bare `:Telescope gitops` opens the picker menu.
      `tests/unit/gitops_spec.lua` opens every export in a scratch repo.

- [x] **Neovide starts on a hit-enter prompt.** (p2) [bug] Fixed in v0.36.1: noice's setup is skipped under Neovide
      (its two "GUI uses ext_cmdline / ext_messages" errors made the prompt), Neovide gets `cmdheight` 1 and nvim-notify
      for `vim.notify`, barbecue's removed `BufModifiedSet` event (the "error with your imports" notice) is `OptionSet
      modified`, and `guifont` uses Neovide's syntax. The vim-matchup E216 and markdown E31 seen with `verbosefile`
      are `silent!` errors and never reach the screen.
- [x] **lua-mimetypes fails to build on plugin update.** (p2) [bug] (added 2026-12-10) (done 2026-12-10 21:55) lazy.nvim runs `luarocks
      --lua-version 5.1`, which picks the LuaJIT binary `~/.local/bin/lua` (2023) from PATH, so luarocks looks for headers
      under `~/.local` and stops with "Failed finding Lua header files". Nothing is installed, so a rest.nvim request with
      an external file body cannot load `mimetypes`. The plugin is pure Lua: in `lua/plugins/main.lua`, set
      `build = false` and add its directory to `package.path`, as `xml2lua` does.
- [x] **oldfiles runs an unquoted filename in a shell.** (p3) [bug] (added 2026-12-10) (done 2026-12-11 06:48) `lua/modules/oldfiles/init.lua:22`
      passes `"touch -a " .. args.file` to `os.execute`, so spaces or shell characters in a filename break it or run as
      commands. Use `vim.uv.fs_utime` or `vim.system` with a list.
- [x] **Empty `v:null/` directory in the repo root.** (p3) [bug] (added 2026-12-10) (done 2026-12-11 07:14) Created 2026-11-14, probably by a
      `mkdir` given an unset (`v:null`) path. Find the caller, then remove the directory.
- [x] **Packer key in the sqlite.lua spec.** (p3) [bug] (added 2026-12-10) (done 2026-12-11 07:09) `lua/plugins/main.lua:876` uses `run =`, which
      lazy.nvim ignores (its key is `build`). Drop it, unless the `sqlite` and `luv` rocks are really needed.
- [x] **copilot-cmp errors on Neovim 0.14.** (p2) [bug] (added 2026-12-10) (done 2026-12-11 04:38) Its `client.is_stopped()` call
      raised an error on every Copilot attach; `lua/configs/copilot-cmp.lua` replaces the check since v0.39.0.

## 7. Docs and code consistency

- [x] **Consolidate documentation into `docs/`.** (p2) [docs] v0.22.0 moved the markdown and keymap dumps from
      `doc/` and `lua/` to `docs/reference/`, indexed in `docs/README.md`. `doc/helpfiles/` stays: it is the source
      dir of `lua/core/commands/help.lua` (`_name.txt` is its naming convention, not drafts).
- [x] **Remove implemented or stale specs.** (p2) [docs] v0.22.0 moved `doc/specs/` to the backup; the open
      ExportColorscheme work is now in "Highlight exporters" (project 9).
- [x] **Duplicate help files.** (p3) [chore] (done 2026-12-11 07:19) `doc/helpfiles/` has near-copies whose tags differ: `_devhints-bash.txt` /
      `devhints-bash.txt`, `_lua-regex.txt` / `lua-regex.txt`, `_keybinds-checklist.txt` / `extended-keys.txt`, and
      `template.txt` (a filled-in `_template.txt`). `doc/ack-test.txt` duplicates `doc/helpfiles/ack-test.txt`, and
      `doc/mini-surround.txt` and `doc/noice.nvim.txt` are copies of the plugins' own help, so `doc/tags` defines
      their tags twice. Keep one of each.
- [x] **Help export bugs.** (p3) [bug] (done 2026-12-11 07:09) `export_help_files` in `lua/core/commands/help.lua` checks `cfg.dir_help`, which
      doesn't exist (so it always calls mkdir), compares the full glob path to `'_template.txt'` (so the template is
      always exported), and runs `:helptags` once per file. Fix the checks and run `:helptags` once at the end.
- [x] **Fold sub-TODO files into this one.** (p2) [docs] (done 2026-12-11 07:19) `lua/configs/bars/TODO.md`, `lua/configs/vimade/TODO.md` and
      `lua/histories/TODO.md` hold open work that `/todo` doesn't see. Move open items here, move design notes to
      `docs/`, and delete the files.
- [ ] **Change histories: `:undo` and `:redo`.** (p3) [feature] (added 2026-12-11) `lua/histories/` does not handle
      them. Configuration sketch: `docs/reference/histories-config.md`. Checked 2026-12-11: nothing loads
      `lua/histories`, so `:HistoryStart` doesn't exist and adding to it has no effect; convey.nvim does its job.
      Decide: remove it, or add undo to convey.
- [ ] **Finish the vimade fade controller.** (p3) [feature] (added 2026-12-11) Plan and open questions:
      `docs/reference/vimade-fade-plan.md`.
- [ ] **Statusline with bars.nvim.** (p3) [feature] (added 2026-12-11) Replace the feline copy; plan:
      `docs/reference/bars-statusline-plan.md`.
- [x] **Triage TODO/FIXME comments.** (p2) [chore] v0.31.2: comments in own code moved to "Ideas from old code comments"
      below, stale ones deleted. What remains: comments from upstream in vendored copies (frecency, egrepify, undo,
      find_pickers, lsp_lines, structlog and others), linked `HACK` notes, and the ones inside dead code.
- [ ] **Consistent comments, style and structure.** (p2) [refactor] v0.31.4 ran StyLua over own code and v0.31.5 added
      one-line headers in `lua/core`, `lua/lib` and `lua/modules`. `lua/configs` and the Telescope extensions get no
      headers on purpose: their filenames already say what they are. Left: one structure for plugin configs (spec in
      `plugins/`, options in `configs/<name>.lua`), to do per directory after project 3.
- [x] **Stale `lua/modules/tmux/CLAUDE.md`.** (p3) [docs] (done 2026-12-11 07:09) "Refactoring Status" lists `step_size`, `get_state()` and a broken
      `vim.tbl_get` in `resize/` and `keymaps.lua`, none of which exist any more, and "Testing" says no tests exist
      while `tests/unit/tmux_*_spec.lua` has five specs. Rewrite both sections; note that tmux next-3.9 prints
      `window_layout` as JSON, which `layout/parse.lua` handles alongside the classic format.
- [x] **Wrong luacheck path in CLAUDE.md.** (p3) [docs] (added 2026-12-10) (done 2026-12-11 07:09) "Formatting" names `.luacheck`; the file is
      `.luacheckrc`.

## 8. Editing behavior

- [x] **Deletes act like yanks.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 09:56) Deleting more than a character (`dip`, visual `d` or
      `x`) fills the clipboard, a tmux buffer and the clipd history, like `y`.
- [x] **Shift by 2 spaces.** (p2) [bug] `<<` / `>>` shifted Markdown by 4: the runtime `ftplugin/markdown.vim` sets
      `shiftwidth=4` unless `g:markdown_recommended_style` is 0, which `vim-options.lua` now sets (v0.17.2). The global
      default was already 2 and visual `<` / `>` already keep the selection (`keymaps.lua`). Other filetypes with their
      own recommended style (e.g. Python's 4) are unchanged on purpose.
- [x] **Wrap code blocks in markdown.** (p3) [feature] Visual `` ` `` in Markdown toggles a code span (charwise, one
      line) or a ``` fence (linewise or multi-line), keeping the selection; on a wrapped selection it unwraps
      (`lua/modules/markdown/backtick.lua`, v0.18.0). No language prompt.
- [x] **Empty nested list item renders as a heading.** (p3) [bug] (done 2026-12-11 07:51) Starting an indented line with `-` under a list item
      styles the line above as an H2 until text follows the dash. This is CommonMark: a line of only `-` under paragraph
      text is a setext H2 underline, and an empty list item can't interrupt a paragraph. render-markdown
      `heading.setext = false` isn't enough on its own: treesitter's markdown `highlights.scm` still captures
      `setext_h2_underline` as `@markup.heading.2`, and about 98 files in `~/zettelkasten` use real setext headings.
      Options: a markdown-local `-` / `o` mapping that inserts a dash, a space and a placeholder until text is typed, or
      a render-markdown custom handler that skips setext H2s whose underline is a single `-` inside a list item.
- [x] **Consistent hard wrapping.** (p2) [feature] Markdown: prettierd reflows prose on save (`proseWrap`/`printWidth`
      120 from `~/.prettierrc.yml`, or a project's prettier config), typing wraps even on lines that were already too
      long (`formatoptions` without `l`), and `J` joins and reflows the paragraph with `gw` (`lua/modules/markdown/prose.lua`,
      `after/ftplugin/markdown.lua`, v0.19.0). Repo Markdown was reflowed once in v0.19.0.
- [ ] **Keep wrapped table rows rendered under the cursor.** (p3) [feature] render-markdown (`pipe_table.wrap`) draws
      a wrapped row as virtual lines over a `conceal_lines` source line, and `Updater:hide()` in
      `render-markdown/core/ui.lua` always drops that mark on the cursor row, so the row collapses to its raw line
      (v0.38.0 only stopped the scroll animation from fighting it). Experiment: override `hide()` so the row stays
      rendered in normal mode and collapses only on `InsertEnter`. Unknowns to check first: where Neovim draws the
      cursor when its line is hidden (`concealcursor` has `n`), and whether `j` / `k` skip the line. Patching plugin
      internals breaks on updates; if it can't be made reliable, the fallback is a read-only rendered reader buffer
      mapped back to the source. Real per-line movement through wrapped cells needs the reader buffer. Tried
      2026-12-11: keeping `replace` marks in `ui.updater.hide` keeps the row rendered, and `j` / `k` don't skip it,
      but Neovim draws the cursor on another row of the table. Not reliable; decide whether to build the reader
      buffer.

## 9. Integrations plugin

Sync this config's highlights and keymaps out to other tools, so key choices and colors stay the same across the
terminal environment.

- [x] **Plugin skeleton.** (p2) [feature] (done 2026-12-11 11:21) A module under `lua/modules/integrations/` (see project 3) with one exporter
      per target and `:Integrations export <target>`. Reuse the existing colorscheme export
      (`docs/reference/colorscheme-export.md`). Targets in v0.52.0: bat, fzf, tmux.
- [ ] **Highlight exporters.** (p2) [feature] Export the active highlights to other formats, starting with a bat /
      sublime `.tmTheme`, then tmux and fzf colors. v0.52.0 exports
      colors to bat, fzf and tmux (`:Integrations export`), and bat 0.27 builds the theme without the error noted
      before. Left: write a report of two Lua tables, the highlight -> scope map used and the map
      of a full theme (catppuccin or tokyonight) with a best-guess match per scope or `""`, so missing highlights are
      easy to add.
- [ ] **Keymap compatibility report.** (p2) [feature] Compare nvim keymaps with zsh (zle and fzf widgets) and tmux
      bindings, list mismatches for the same action (file picker on `<C-p>` in nvim should be the fzf file widget in
      zsh; window navigation keys should match tmux pane navigation), and suggest changes.
- [ ] **AI-assisted analysis.** (p3) [feature] Use the existing LLM setup (codecompanion, `lua/configs/codecompanion/`)
      to map actions across tools whose bindings can't be matched by name, and to review other projects' keymaps for
      ways to make them more like nvim.
- [ ] **Generate integration code.** (p3) [feature] For the common targets (zsh, tmux, fzf, bat, lazygit), write the
      config snippets automatically from the report, for review before they land in `~/.shell` or `~/.tmux.conf`.

## 10. Ideas from old code comments

Collected from `TODO` comments in the code on 2026-11-04 (v0.31.2). Nothing here has been checked for still being wanted;
drop what no longer is.

- [ ] **Keymap ideas.** (p3) [feature] `core/keymaps.lua`: detect fold lines for the variable at the old line 82; tell vim
      and Lua apart and strip comments in the line-execute mapping; visual `<C-u>` / `<C-w>`; a which-key screen for the
      command line; operator mapping with shift/ctrl enter in visual mode; disable `<C-V>` in alacritty; return to the
      original position after select all; save the last visual selection before undo; swap and toggle `_` and `|`; a
      git-dir precheck for git mappings. `oil.open_float` did not work from a `<cmd>` mapping.
- [ ] **Command ideas.** (p3) [feature] `core/commands/`: attach buffer commands to the alternate service; toggle search
      and very magic modes in the command line and reopen it to show a notification; resume the visual selection after
      switching; handle `[-]` and `[ ]` in the Markdown autocmd; start page as last buffer; more `<C-S->` window keys.
      `help.lua`: editing a helpfile opens its source, export on save, consistent tag prefixes.
- [ ] **Autocommand and startup ideas.** (p3) [feature] Build helptags in `doc/` automatically; bring back the indented
      lines toggle (pandoc vs markdown); handle startup messages and `v:errmsg`.
- [x] **Use the Lua API for abbreviations.** (p3) [refactor] (done 2026-12-11 07:41) `core/abbreviations.lua` and `utils/core.lua` `ftAbbr` still
      call `inoreabbrev`; `vim.keymap.set("ia", ...)` has been available since Neovim 0.10.
- [ ] **Noice ideas.** (p3) [feature] `configs/noice/`: popup with previous messages collapsed; scrolling and prepending
      in multiline views; enter on shift+enter, clear on ctrl+enter; a hotkey to toggle notify/popup/split views; a
      cmdline-and-popup preset; live eval (lua, shell, json, html, sql, git, chrome-remote, awk/grep/sed) with stackable
      data sources, help and examples; set the syntax to the filetype on the route at `routes.lua:84`.
- [ ] **Mini plugin ideas.** (p3) [feature] align: a column alignment step and a help screen. bracketed: dynamic `[[` and
      `]]`. move: replace it and unimpaired with a custom command that adds lines at the end of the file. operators:
      shift/ctrl enter in visual mode. surround: yank-surround text object, `n`/`N` traversal. visits: project and
      worktree data.
- [ ] **Other plugin config ideas.** (p3) [feature] barbecue: gradient arrows, right-hand orientation. bigfile: custom vim
      options. debugprint: motions before the output line, custom output function, insert on print. hydra: mini-surround
      search and autopair fast-wrap heads, a map with a virtual text handler, popup windows that are not notify.
      cmp: `<C-p>` / `<C-n>` with no words after the cursor, prefer this source over `nvim_lsp` on duplicates. dbee:
      autocmd on main window close. reactive: a different cursorline for the first which-key `d`. recall: more filter
      keys. registers: `j`/`k`, live paste preview, line count. substitute: a `Subs` description. all-recent: buffers per
      project. leaderf: directory options, alternate-file highlighting and last-edited time. which-key picker: function
      names as descriptions. tiny-glimmer: other paste keys. treesj: go to the first parenthesis on a non-toggleable node,
      hover with the node format. matchup: `<C-%>` as `[%`. yanky: `gcp`/`gbp` with indent, `gc<`/`gb<` inline.
- [ ] **Plugin config problems.** (p3) [bug] `vimade`: detect when it did not load, and why (`vimade/utils.lua`).
      `nvim-github-codesearch`: escape characters, highlight labels, the `per_page` problem. `projects` Telescope
      extension: a highlight sync problem.
- [ ] **Module ideas.** (p3) [feature] gitops: search all history (`git grep foo $(git rev-list --all)`). registers:
      optional hover output, keep the source filetype, an option at `ui.lua:226`. runner restart: keep the mode line at
      the bottom. sidebar: calculate the width, move global keymaps to config. stats info panel: more configuration
      points such as `selection_strategy`. projects: lock the project directory until the original buffer changes it.
      A plugin with a persistent mode (`plugins/main.lua`).
- [ ] **Library ideas.** (p3) [feature] logger: truncating, banner and time format options; only keys and max values in
      the inspect parser; pull message strings out of keyed objects in `notify.lua`; tmux pane width and a clearing
      function in `sinks.lua`. lodash: merge descriptions and examples with lookups. helptags: ignore tag comments starting
      with `;`. options picker: only show `option_str`. quality-of-life: treesitter for pattern and flags. devhints:
      pixels and percentages in `hintsbox.lua`.

## 11. Mason packages

- [ ] **sqlls needs a pinned dependency.** (p3) [bug] (added 2026-12-11 05:17) sql-language-server 1.7.1 crashes with
      vscode-languageserver-protocol 3.18. Pinned to 3.16.0 with `overrides` in
      `~/.local/share/nvim/mason/packages/sqlls/package.json`; reinstalling it in Mason removes the pin.
- [x] **jdtls cannot run or update.** (p3) [chore] (added 2026-12-11 05:17) (done 2026-12-11 05:18) Java is not installed, and
      Mason's download of 1.64.0 is a 404. Removed in v0.39.3.

## 16. Tests, releases and docs

- [x] **Integration tests never run.** (p1) [test] (added 2026-12-11) (done 2026-12-11 06:48) `scripts/run_minitest.lua` exits 0 before
      mini.test runs its queued cases, so they always pass. Wait for `MiniTest.is_executing()` to end and fail on any
      failure. Several cases check nothing or look for things that moved.
- [x] **push.sh can push unmeasured changes.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48) Its metrics commit takes the whole
      index, so anything staged during the benchmark goes out; a release made meanwhile is pushed unmeasured. Check
      that HEAD has not moved, commit only the two files, and share a lock with release.sh.
- [x] **Benchmark history mixes two machines.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48) `benchmarks/history.tsv` has no
      host column, so averages and slowdown warnings compare different computers (see project 5). Add the host and
      compare like with like.
- [x] **Unit tests use the real clipboard.** (p2) [test] (added 2026-12-11) (done 2026-12-11 06:48) `tests/unit/system_spec.lua` sets
      the `+` register. Set an in-memory `vim.g.clipboard` in `tests/minimal_init.lua`.
- [x] **Test timeouts cannot stop a stuck loop.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:48) `scripts/run_tests.sh:84` sends
      only SIGTERM, which a Lua loop ignores; mini.test, Python and bats have no limit. Use `timeout -k 5` everywhere.
- [x] **Tests that test nothing.** (p2) [test] (added 2026-12-11) (done 2026-12-11 07:03) `unicode_search_spec` finds no data and
      accepts any table; `example_spec` and most of `utils_spec` test Neovim itself. Use fixtures, or delete them.
- [x] **Tests read the installed config.** (p2) [test] (added 2026-12-11) (done 2026-12-11 07:03) Several specs use `~/.config/nvim`
      instead of the checkout, which blocks CI and worktrees.
- [x] **A benchmark failure can abort a push.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:48) `benchmarks/bench.py:388-440`: a
      missing `lazy-lock.json`, missing cloc output or a dead Neovim raises errors that are not caught.
- [x] **Catch these bugs with tests.** (p2) [test] (added 2026-12-11) (done 2026-12-11 07:19) A spec that checks each `<cmd>` in
      `core/keymaps.lua` names a real command; one that runs every gitops and `:Stats` entry; and a lint of plugin
      specs (`opts` with a config file, misplaced specs, configs that never call setup).
- [x] **release.sh and coverage.sh recovery.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 06:48) release.sh cannot resume if tagging
      fails and does not check the branch; coverage.sh adds old statistics after a failed run.
- [x] **Wrong statements in the docs.** (p3) [docs] (added 2026-12-11) (done 2026-12-11 07:03) `docs/README.md` and `benchmarks/README.md`
      describe the old metrics.
- [x] **No README or LICENSE.** (p3) [docs] (added 2026-12-11) (done 2026-12-11 08:53) The repo is public and includes third-party code
      without its licenses. Add both, and a list of sources.
- [x] **luacheck cleanup.** (p3) [chore] (added 2026-12-11) (done 2026-12-11 07:19) About 1,200 warnings over own code (173 undefined
      globals, many in the files above). Fix the undefined ones, then check them at release.
- [x] **Undefined globals in unloaded code.** (p3) [chore] (added 2026-12-11) (done 2026-12-11 07:51) What luacheck still finds:
      `configs/chrome-remote/inspect.lua`, `configs/codecompanion/adapters/`, and the telescope `cmp` and `tester`
      extensions. Nothing loads them; fix or remove each with its feature. Removed, but for `codecompanion/adapters/`,
      which "CodeCompanion extensions are never loaded" covers.
- [ ] **Plugins use functions removed in Neovim 0.15.** (p2) [chore] (added 2026-12-11) `vim.F.if_nil` and the
      `vim.uri_from_*` names: hover.nvim, mcphub and telescope (`:checkhealth vim.deprecated` lists callers). Our own
      code is done. Update or replace those plugins. Checked 2026-12-11: the telescope
      fork is done. Left at startup: plenary (`log.lua`), git-conflict, telescope-hop, -import, -media, -heading and
      -cmdline, all other people's plugins. The hover fork is done in its v0.1.0.
- [x] **Smoke test is slow and always exits 0.** (p3) [test] (added 2026-12-11) (done 2026-12-11 07:03) With `SMOKE_PLUGINS=all` it takes 5-10
      minutes and ends in `qa!` even after errors. Exit 1 on errors or hangs, and shorten the 300 ms wait per plugin.

## Completed

### 1. Update deprecated code after the Neovim update (completed 2026-12-11)

- [x] **Deprecated API migration.** (p1) [chore] Replaced every deprecated API in the config and added
      `tests/unit/deprecated_api_spec.lua` to keep them out (v0.13.0 - v0.14.0). The table and what was left upstream
      are in `docs/reference/deprecated-apis.md`.

### 15. Own modules (completed 2026-12-11)

- [x] **Timers and autocommands that never stop.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:55)
      `modules/tmux/resize/resize.lua:33`: a 1 s timer keeps running and mini.animate stays off after resizing from a
      right or lower split. `modules/tail/commands.lua:78`: `:TailStop` errors first, so the 5 s timer runs on.
      `components/beacon.lua:402,538`: an error every 100 ms after `G` then `dap`; `:Beacon enable` fails.
- [x] **Color scan is slow.** (p2) [perf] (added 2026-12-11) (done 2026-12-11 06:58) `modules/components/color.lua:277` rescans buffers
      under 500 lines when the cursor settles, compiling 3 regexes per line; group names collide and `#abc` expands
      wrongly. Compile once and scan only visible changes.
- [x] **gitops picker errors.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:58) `search/show_custom_functions.lua:94` omits
      `opts`, so "Git branches" and "Search in content history" fail. `utils/git.lua:27-153` builds wrong or unquoted
      shell commands; use `vim.system` with argument lists.
- [x] **Quickfix list shows wrong names.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:55)
      `modules/components/quickfix/init.lua:189` treats entries with no buffer (`:make`, `:cexpr`) as the current
      file.
- [x] **Picker history is empty.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:55)
      `telescope/_extensions/pickers_history/handler.lua:54` clears its list and never reloads it, so previous and
      next do nothing and the database grows.
- [x] **`:Stats` subcommands fail.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 07:03) `modules/stats/`: keys `list`, `table` and
      `tree` error, views stay empty (swapped arguments in `sinks.lua`), and the file count freezes the editor.
- [x] **`:AltAssign` and `:AltClose` fail.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 06:58) `modules/alt/assign.lua:10,77`
      indexes a string and uses an undefined `file`; `alt.lua` does not escape paths.
- [x] **devdocs2 fails without a registry.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 07:09) The list errors when no registry
      exists, a failed download is saved as one, and `:DevdocsOpenCurrent` ignores the file type.
- [x] **Pane navigation calls tmux every time.** (p3) [perf] (added 2026-12-11) (done 2026-12-11 07:03)
      `modules/tmux/navigation/navigate.lua:27` blocks on 1-3 `tmux` calls per press, even between splits.
- [x] **Enhanced find files runs `fd` per key.** (p3) [perf] (added 2026-12-11) (done 2026-12-11 07:14)
      `telescope/_extensions/enhanced_find_files.lua`.
- [x] **Smaller module bugs.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 07:14) `:RunFile` does nothing; the oldfiles picker maps
      keys in one mode only; the `dotfiles`, `dumb_jump` and `fences` extensions require missing modules;
      `modules.tracker.setup` is all comments; `lsp_hover` autocommands run though their key is overridden.

### 13. Broken keys, commands and file types (completed 2026-12-11)

- [x] **Colorscheme changes raise an error.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48)
      `modules/components/term_sync.lua:22` calls `_G.is_within_termux`, which nothing defines. Reproduced: `doautocmd
      ColorScheme` fails; UIEnter and UILeave use it too. Remove the check and give the autocommands a group.
- [x] **`:grep` does not search.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `core/options/vim.lua:39` sets `grepprg` to the
      text `set grepprg=rg ...` (seen live). Use `rg --vimgrep --no-heading --smart-case`.
- [x] **`<leader>g` picker keys lack `lua`.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `core/keymaps.lua:1686-1714` uses
      `<cmd>require(...)`, an unknown command. `gb` is hidden by the gitsigns map; `gs` also names the wrong picker.
- [x] **Opening some files changes keys everywhere.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `after/ftplugin/lua.lua:25`
      maps `<F5>` globally to `:Reload3`, replacing DAP Continue; `vue.lua` maps `]]` and `[[` globally to a search
      that never matches; `c.lua` sets indent options globally. Make them buffer-local.
- [x] **HTML and spidercode matches pile up.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `after/ftplugin/html.lua:16` adds 7
      `matchadd()` patterns per FileType event and never removes them; they stay in the window for the next file.
- [x] **HTML uses a missing indent function.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `core/autocommands/init.lua:19`
      sets `indentexpr=JavascriptIndent()`, which nothing defines. Delete it.
- [x] **Dockerfiles get filetype `Dockerfile`.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `core/autocommands/init.lua:76`
      sets a capital D after `filetype.lua` has set `dockerfile`, so ftplugin and syntax do not match. Delete both
      lines.
- [x] **Visual `@` fails.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `core/keymaps.lua:658` has `<C-u>` inside `<cmd>` (the
      map is live) and hides the working one in `plugin/functions.user.vim`. Delete it.
- [x] **Terminal window keys miss a `<`.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `core/keymaps.lua:1822-1830`:
      `<C-w><C-j/k/l>` type `C-w>j` instead of moving.
- [x] **`:Reload` is unreliable.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `core/commands/reload.lua`: errors on top-level
      files, tests `filereadable()` as a boolean (0 is true in Lua), and runs each module twice.
- [x] **`vim.print` is replaced by a lossy version.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:58)
      `lib/logger/debug/init.lua:44` shows only the first argument, shows nil as `{}`, returns nothing, and leaves a
      global `gF` map that errors.
- [x] **Buffer history errors on deleted buffers.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52)
      `core/commands/buffer.lua:50,63,74` (`<M-Tab>`, `<leader>bb`, `<M-C-O>`) does not check that a buffer still
      exists.
- [x] **SilenceToggle does not restore.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `core/commands/silence.lua:102-135`
      resets nvim-notify to its defaults and restarts LSP only in the current buffer.
- [x] **Format keys set too early.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `core/lsp/init.lua:74` sets keys before
      per-server capabilities are turned off, so `<leader>ff` fails in Lua, TypeScript, bash and CSS. It should call
      conform.
- [x] **Command abbreviations fire in searches.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:52) `cabbrev` in
      `configs/nvim-genghis.lua:39-46` and `core/abbreviations.lua:55` also expands after `/`, so `/File` searches for
      `Genghis`; codecompanion's `cc` replaces quickfix `:cc`. Guard with `getcmdtype()`.
- [x] **Clashing plugin keys.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 08:11) sshfs and multicursor both use `<leader>m*` (`mm`,
      `mu`); snacks scratch and iswap both use `<leader><`; iswap takes the spelling motions `[s` and `]s`;
      `<leader>Gp` is both git push and a Python REPL.
- [x] **Smaller broken keys and commands.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 07:09) `core/keymaps.lua`: `g!!`, `<M-,>`,
      `<M-.>` and `<leader>uo` use undefined values. `after/ftplugin/sql.lua` takes `<leader>w` for a missing plugin.
      `:ToggleVerbose` and `:RefreshLSP` fail; `:KeymapsTree` is always empty; the eslint autofix names an old
      command. `plugin/hmts.lua:122` may fail on Nix files.

### 14. Plugin configs (completed 2026-12-11)

- [x] **`:FormatDisable` does not stop formatting.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48) `configs/conform.lua:136`:
      `format_after_save` ignores the flag and formats again after each save. Remove it, and add the commands to the
      spec's `cmd`, since they do not exist before the first save.
- [x] **Debugging cannot start.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 08:03) `plugins/dap.lua` has keys but the config
      defines no adapters or configurations. Add `configs/nvim-dap.lua` (Lua, Python) and call `utils.apply_configs`.
- [x] **CodeCompanion extensions are never loaded.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 08:03) `extensions/` and `adapters/` in
      `configs/codecompanion/` are dead, so `:CodeCompanionHistory` does not exist. Enabling history saves every chat
      and asks the model for titles. Needs a decision.
- [x] **Kiwi ignores its wiki paths.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:55) `configs/kiwi.lua:1` passes two tables
      where `setup` takes one list, so it uses `~/wiki`. The two names look swapped as well.
- [x] **tiny-code-action loses its config.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:55) In `plugins/lsp.lua:30` the Telescope
      and fzf-lua specs are list entries of the plugin instead of `dependencies`.
- [x] **`:Other` loses most of its mappings.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:55) `configs/other.lua:272`: `unpack()`
      in mid-table keeps one value. Use `vim.list_extend`.
- [x] **"Share with CodeCompanion" errors.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:55) `ga` in `configs/oil.lua` and
      `configs/mini-files.lua` uses fields codecompanion has renamed. Share one helper, as `:CodeCompanionShare` does.
- [x] **Plugins broken by nvim-treesitter `main`.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 07:14) FeMaco and nvim-js-actions
      require modules that branch no longer has; LunarVim/bigfile's treesitter feature does nothing, and
      snacks.bigfile is on too. Remove all three; otter.nvim covers FeMaco.
- [x] **Mappings to functions that no longer exist.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:55) refactoring's `gor` and
      `<leader>rr` (`configs/refactoring.lua:37,51`) and yanky's `<leader>p[` / `<leader>p]`
      (`configs/yanky.lua:109`).
- [x] **Markdown opens slowly.** (p2) [perf] (added 2026-12-11) (done 2026-12-11 08:03) The site's `queries/markdown/injections.scm` combines
      HTML blocks, so any parse scans the whole file (515 ms, 230 ms without, for 888 lines; measured by the nvcat
      session with `--clean`). A copy in `queries/markdown/` without that line fixes it, but a lone `</details>` loses
      its color and the copy needs refreshing. Needs a decision.
- [x] **lazy.nvim settings at the wrong level.** (p3) [perf] (added 2026-12-11) (done 2026-12-11 08:37) `utils/lazy/setup.lua:78,87`:
      `rtp.disabled_plugins` belongs under `performance` and `custom_keys` under `ui`; both are ignored.
- [x] **Config files silently replace `opts`.** (p2) [refactor] (added 2026-12-11) (done 2026-12-11 07:14) `utils/lazy/configs.lua:35`
      drops a spec's `opts` and inline `config` when a config file matches (nvim-cmp, jq-playground, mini.jump2d,
      leetcode). Warn, or pass `opts` on.
- [x] **Smaller dead plugin settings.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 07:14) The `gitcommit` completion sources are never
      registered; dev-tools leaks a global `opts` and wraps `vim.ui.select`.
- [x] **Prune old and duplicate plugins.** (p3) [chore] (added 2026-12-11) (done 2026-12-11 08:03) telescope-rg (old name of
      telescope-live-grep-args), nvim-code-action-menu (listed twice), lspsaga fork, ntangle-lsp, lsp-colors,
      codeexplain, dressing (archived), taskwiki (its build uses a dead URL).
- [x] **Lint on save.** (p3) [feature] (added 2026-12-11) (done 2026-12-11 08:37) nvim-lint loads on every BufReadPre but runs only
      through `:Lint`. Run it on BufWritePost, or load it on the command.
- [x] **Load more plugins on demand.** (p3) [perf] (added 2026-12-11) (done 2026-12-11 07:41) No trigger, so loaded at start:
      github-nvim-theme, dbee, graphql, jq, convert, kiwi, grug-far, sshfs. nvim-projector pulls in neotest every
      session. Measure before and after.

### 12. Data loss and safety (completed 2026-12-11)

- [x] **Saving .jsonc and .json5 deletes comments.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48) `configs/conform.lua:28` runs
      fixjson on json, jsonc and json5; run by hand, it dropped a comment and rounded a 20-digit number. Use prettierd
      alone for all three.
- [x] **Triple Backspace quits without saving.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48)
      `core/commands/termints/init.lua:6` maps normal-mode `<BS><BS><BS>` to a silent `:qall!` (seen live). Line 12
      also maps `<BS>` to `:noh`, which overrides the AltLoad map in `core/keymaps.lua:343` and adds a wait. Delete
      both.
- [x] **`:Restart` and `:RestartCmd` discard unsaved buffers.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48)
      `modules/runner/commands/restart.lua` writes a session, then `quitall!`. Use `confirm qall` or the built-in
      `:restart`.
- [x] **Skeletons can overwrite a buffer.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48)
      `core/autocommands/skeletons.lua:31-46`: on FileType it takes "not on disk" for "empty" and replaces all of
      buffer 0 after a delay. Pasting into an unnamed buffer and `:set ft=python` loses the text; remote (scp) files
      are at risk too. Use `ctx.buf`, require one empty line, and run on BufNewFile.
- [x] **CSS files run `.nvim.lua` from any directory.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48)
      `after/ftplugin/css.lua:16` sources it from the cwd without a trust check, so opening CSS in a cloned repo runs
      its code. Use `vim.secure.read()` or `exrc`.
- [x] **Avante approves every tool call.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48) The installed default is
      `behaviour.auto_approve_tool_permissions = true` and `configs/avante.lua` does not change it, so the agent can
      run shell commands and edits without asking. Set it to false or to a list of read-only tools. The unpinned `npx
      @zed-industries/claude-code-acp` also looks superseded upstream.
- [x] **Shada rereads overwrite registers and marks.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48) `modules/oldfiles/init.lua`
      runs `wshada` and `rshada!` after every save, which pulls in other instances' registers;
      `telescope/_extensions/oldfiles.lua:163` runs `rshada!` with no write first, so a fresh `"a` register is lost.
      Drop the `!`, or refresh only `v:oldfiles`.
- [x] **`:FormatCommandLine` hangs on `&`.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 06:48) The tokenizer in
      `modules/format_cmdline.lua:100` never advances past a lone `&`, so `2>&1` or `cmd &` loops forever. It also
      puts `&&` and `|` at the start of the next line without a `\`.
- [x] **`:GlyphEscape` can corrupt code.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:58) `modules/glyph-guard/fixer.lua:22`
      takes `--` or `#` inside a string for a comment, and escapes inside `[[ ]]` where they do not work.
      `:GlyphEscapeQF` then saves every file in the current quickfix list without asking.
- [x] **Undo picker edits the live buffer.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 06:55) `modules/undo/generate.lua` walks
      history with `:undo` and has no restore on error, so a failure midway leaves old text. Replay in a scratch
      buffer, or always restore.
- [x] **`:Trash` reports success too early.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 06:55) `core/commands/system.lua:45` wipes
      the buffer when `trash-put` starts, not when it succeeds. Check the exit code.
- [x] **Save backups are never pruned.** (p3) [chore] (added 2026-12-11) (done 2026-12-11 08:53) `core/autocommands/misc.lua:72` writes
      one per save and minute; `~/.local/share/nvim/backup` has 5,468 files (41 MB). Prune by age or count.
- [x] **Claude settings are tracked in a public repo.** (p2) [chore] (added 2026-12-11) (done 2026-12-11 08:03)
      `.claude/settings.local.json` and `lua/modules/tmux/.claude/settings.local.json` hold local permissions and home
      paths (no credentials found). Both are already gitignored; untrack them.

### 2. Remove orphaned config and code (completed 2026-12-11)

- [x] **Unreferenced Lua modules.** (p2) [chore] v0.21.0 moved 275 modules that nothing requires to the backup,
      among them `colorschemes/nord-nvim/` (57), `utils/` (27), `stats/` (17), `tracker/` (13) and the unloaded
      `configs/hydra`, `codecompanion` and `chrome-remote` submodules. Kept: modules loaded by a string-built name
      (`tracker/sources`, `satellite/handlers`, `configs/telescope/actions`), overrides of installed-plugin modules
      (`lazy/`, `u/`, `yanky/storage/sqlite.lua`, ...) and LuaLS type files.
- [x] **Configs without a plugin spec.** (p2) [chore] v0.21.0 moved the 87 configs that lazy matches to no spec and
      nothing requires, plus the 10 unreferenced `*-example` / `reference` files, to the backup.
- [x] **Disabled plugin specs.** (p2) [chore] v0.21.0 removed 27 disabled specs and backed up their configs (spec text
      in `~/.local/backup/nvim/lua/plugins/removed-disabled-specs.lua`). Kept with a reason comment: lualine, windline,
      quicknote, markpan.
- [x] **Upstream defaults copies.** (p3) [docs] (done 2026-12-11 07:19) `*.defaults.lua` copies of upstream plugin defaults (avante, helpview,
      mini-diff, mini-files, mini-jump2d, mini-visits, neo-tree, nvim-colorizer, navbuddy, oil, yazi) are
      loaded by nothing. Move the ones worth keeping to `docs/reference/plugin-defaults/` and delete the rest.
- [x] **Committed scratch space.** (p3) [chore] (done 2026-12-11 07:19) `scratch/`: move it out of the repo or gitignore it
      (`lua/configs/tmp/` went to the backup in v0.21.0)
- [x] **Commented-out code blocks.** (p3) [refactor] (done 2026-12-11 11:16) v0.31.3 removed 355 blocks of 5+ lines (about 5,000 lines) that parse
      as Lua or are clearly code, outside vendored copies, `*.defaults.lua` and the in-progress `tracker` and `runner`;
      disabled plugin specs moved to `docs/reference/commented-out-plugin-specs.md`, the rest is in
      `~/.local/backup/nvim/commented-code-2026-11-04.md`. Left: about 2,200 lines of mixed notes and code that need
      reading, and blocks under 5 lines, kept on purpose as option toggles. v0.48.1 removed another 2,900 lines of dead
      code and pasted output from 26 files (`~/.local/backup/nvim/commented-code-2026-12-11.md`); the large blocks left
      are cheat sheets and plugin notes, kept. Of the
      blocks of 5-14 lines, 3 held dead code, removed in v0.52.0 (`commented-code-2026-12-11b.md`); the others are
      notes or switched-off options, kept.
- [x] **`lib/mapper/utils.lua` does not parse.** (p3) [bug] (done 2026-12-11 07:09) Line 6-7 has a statement after `return`, and nothing requires
      the file. Fix or back it up.
- [x] **Orphaned top-level modules.** (p2) [chore] (done 2026-12-11 07:51) Nothing requires `lua/quickfix/`, `lua/notifications/` (only a
      commented-out line in `init.lua`), `lua/histories/`, `lua/watcher/`, `lua/winsizer/`, `lua/llm-prompts.lua` or
      `lua/llm-providers.lua` (used only by `llm-prompts`). Found during the `lua/` layout refactor, which left them in
      place. Move the ones worth keeping to `lua/modules/` and wire them up, back up the rest. All backed up in v0.43.0
      but `lua/histories/`, which "Change histories" builds on.
- [x] **Drop the `tmux setenv custom_path` call in `set_window_title`.** (p3) [bug] (done 2026-12-11 07:09)
  `lua/core/autocommands/misc.lua` runs `tmux setenv custom_path <cwd>` only when `$TMUX` is unset (inverted), so
  it writes to whatever default server is running, blocks startup with `os.execute`, and splits a cwd with spaces.
  Nothing reads `custom_path` any more (only archived tmux snippets and a commented line in `dirhistory.zsh`).
  Remove the call; `tests/unit/window_title_spec.lua` stubs `os.execute` because of it.
