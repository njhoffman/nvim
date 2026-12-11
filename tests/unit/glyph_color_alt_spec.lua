describe("glyph-guard fixer", function()
  local fixer = require("modules.glyph-guard.fixer")

  it("finds no comment inside a string", function()
    for _, line in ipairs({ 'local x = "a -- b"', "local x = [[a -- b]]" }) do
      local code, base = fixer.parse_comment(line, "--")
      assert.are.equal(line, code)
      assert.is_nil(base)
    end
    assert.are.equal('x="${a#b} #c"', (fixer.parse_comment('x="${a#b} #c"', "#")))
    assert.are.equal("x=${a#b}", (fixer.parse_comment("x=${a#b}", "#")))
  end)

  it("finds the comment after a string", function()
    local code, base = fixer.parse_comment([[local x = "a \" -- b" -- c]], "--")
    assert.are.equal([[local x = "a \" -- b" ]], code)
    assert.are.equal("c", base)
  end)

  it("leaves glyphs in a [[ ]] string", function()
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].filetype = "lua"
    local lines = { "local a = [[", "\u{E0B0}", "]]", 'local b = "\u{E0B0}"' }
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    local function finding(lnum, col)
      return {
        lnum = lnum,
        col = col,
        size = 3,
        cp = 0xE0B0,
        char = "\u{E0B0}",
        codepoint = "U+E0B0",
      }
    end
    fixer.apply_buffer(buf, { finding(2, 0), finding(4, 11) }, {})
    local after = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    assert.are.same(vim.list_slice(lines, 1, 3), vim.list_slice(after, 1, 3))
    assert.is_truthy(after[4]:find("\\u{E0B0}", 1, true))
  end)
end)

describe("components.color", function()
  local color = require("modules.components.color")

  local function group(text)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { text })
    color.color_line(buf, 0)
    local mark = vim.api.nvim_buf_get_extmarks(buf, color.ns, 0, -1, { details = true })[1]
    return mark and vim.api.nvim_get_hl(0, { name = mark[4].hl_group }).bg
  end

  it("expands short colors", function()
    assert.are.equal(0xaabbcc, group("x #abc y"))
  end)

  it("shows long colors", function()
    assert.are.equal(0x123456, group("x #123456 y"))
  end)

  it("ignores five digits", function()
    assert.is_nil(group("x #12345 y"))
  end)
end)

describe("modules.alt", function()
  local state = require("modules.alt.state")
  local assign = require("modules.alt.assign")
  local dir = vim.fn.tempname()

  it("pairs two files and finds the other one", function()
    local notify = vim.notify
    vim.notify = function() end
    vim.fn.mkdir(dir, "p")
    vim.cmd("silent! %bwipeout!")
    state.alts = {}
    vim.cmd.edit(dir .. "/one")
    vim.cmd.edit(dir .. "/two")
    assign.assignAltFile()
    assert.are.same({ { dir .. "/two", dir .. "/one", true } }, state.alts)
    assert.has_no.errors(function()
      assign.lookupAltFile({ match = dir .. "/two" })
    end)
    vim.notify = notify
    assert.are.equal(dir .. "/one", vim.fn.fnamemodify(vim.fn.getreg("#"), ":p"))
  end)
end)

describe("vim.print replacement", function()
  local debuglog = require("lib.logger.debug")

  it("shows every value and returns them", function()
    local shown
    package.loaded["notify"] = {
      notify = function(text)
        shown = text
      end,
    }
    local a, b = debuglog.dbg(1, nil)
    assert.are.equal("1 nil", shown)
    assert.are.equal(1, a)
    assert.is_nil(b)
    debuglog.dbg(nil)
    assert.are.equal("nil", shown)
    package.loaded["notify"] = nil
  end)
end)

vim.opt.rtp:append(vim.fn.expand("~/git/telescope.nvim"))

describe("gitops.utils.git", function()
  local git = require("modules.gitops.utils.git")

  it("gives hashes, and nothing for unknown names", function()
    local head = vim.trim(vim.fn.system("git rev-parse HEAD"))
    assert.are.equal(head, git.branch_hash("HEAD"))
    assert.are.equal(
      vim.trim(vim.fn.system("git rev-parse HEAD~")),
      git.previous_commit_hash("HEAD")
    )
    assert.are.equal("", git.branch_hash("no; such"))
  end)

  it("finds files on a commit, spaces and all", function()
    assert.is_true(git.file_exists_on_commit("HEAD", "init.lua"))
    assert.is_false(git.file_exists_on_commit("HEAD", "no such file; echo"))
  end)
end)
