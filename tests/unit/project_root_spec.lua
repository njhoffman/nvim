-- Project root detection (project_nvim/root.lua)

describe("project_nvim root", function()
  local root = require("project_nvim.root")
  local get_clients = vim.lsp.get_clients
  local tmp

  local function config(opts)
    require("project_nvim.config").init(vim.tbl_extend("force", { ignore_lsp = {} }, opts or {}))
  end

  local function file(path, name)
    vim.fn.mkdir(tmp .. "/" .. path, "p")
    vim.fn.writefile({ "x" }, tmp .. "/" .. path .. "/" .. name)
  end

  local function open(path)
    vim.cmd.edit(tmp .. "/" .. path)
  end

  local function client(fields)
    vim.lsp.get_clients = function()
      return { vim.tbl_extend("force", { name = "ls", filetypes = {} }, fields) }
    end
  end

  before_each(function()
    vim.cmd("silent! %bwipeout!")
    tmp = vim.uv.fs_realpath(vim.fn.fnamemodify(vim.fn.tempname(), ":h")) .. "/roots"
    vim.fn.mkdir(tmp, "p")
    file("project/src", "a.lua")
    file("project2", "b.lua")
    config()
  end)

  after_each(function()
    vim.lsp.get_clients = get_clients
    vim.cmd("silent! %bwipeout!")
    vim.fn.delete(tmp, "rf")
  end)

  describe("from a language server", function()
    it("is the workspace folder that holds the file", function()
      client({ workspace_folders = { { name = tmp .. "/project" } } })
      open("project/src/a.lua")
      assert.are.same({ tmp .. "/project", "ls" }, { root.find_lsp_root() })
    end)

    it("is not a folder whose name only starts the same", function()
      client({ workspace_folders = { { name = tmp .. "/project" } } })
      open("project2/b.lua")
      assert.is_nil(root.find_lsp_root())
    end)

    it("survives a workspace folder that is gone", function()
      client({ filetypes = { "lua" }, workspace_folders = { { name = tmp .. "/gone" } } })
      open("project/src/a.lua")
      vim.bo.filetype = "lua"
      assert.has_no.errors(root.find_lsp_root)
    end)

    it("skips ignored servers, and no server gives none", function()
      config({ ignore_lsp = { "ls" } })
      client({ workspace_folders = { { name = tmp .. "/project" } } })
      open("project/src/a.lua")
      assert.is_nil(root.find_lsp_root())
      vim.lsp.get_clients = function()
        return {}
      end
      assert.is_nil(root.find_lsp_root())
    end)
  end)

  describe("from patterns", function()
    local function find(patterns)
      config({ patterns = patterns })
      return (root.find_pattern_root())
    end

    it("is the nearest parent with the file", function()
      file("project", "Makefile")
      open("project/src/a.lua")
      assert.are.equal(tmp .. "/project", find({ "Makefile" }))
    end)

    it("matches globs", function()
      file("project", "x.sln")
      open("project/src/a.lua")
      assert.are.equal(tmp .. "/project", find({ "*.sln" }))
    end)

    it("matches a directory's name, its parent's and any ancestor's", function()
      open("project/src/a.lua")
      assert.are.equal(tmp .. "/project", find({ "=project" }))
      assert.are.equal(tmp .. "/project/src", find({ ">project" }))
      assert.are.equal(tmp .. "/project/src", find({ "^roots" }))
    end)

    it("tries a group at each level before the next pattern", function()
      file("project", "outer")
      file("project/src", "inner")
      open("project/src/a.lua")
      assert.are.equal(tmp .. "/project/src", find({ { "outer", "inner" } }))
      assert.are.equal(tmp .. "/project", find({ "outer", "inner" }))
    end)

    it("skips a directory that an exclusion matches", function()
      file("project", "Makefile")
      file("project/src", "Makefile")
      open("project/src/a.lua")
      assert.are.equal(tmp .. "/project", find({ { "!=src", "Makefile" } }))
    end)

    it("is none when nothing matches", function()
      open("project/src/a.lua")
      assert.is_nil(find({ "=no such directory" }))
    end)
  end)

  it("uses the detection methods in order", function()
    file("project/src", "Makefile")
    client({ workspace_folders = { { name = tmp .. "/project" } } })
    open("project/src/a.lua")
    config({ detection_methods = { "lsp", "pattern" }, patterns = { "Makefile" } })
    assert.are.same({ tmp .. "/project", 'lsp "ls"' }, { root.get_project_root() })
    config({ detection_methods = { "pattern", "lsp" }, patterns = { "Makefile" } })
    assert.are.same({ tmp .. "/project/src", "pattern Makefile" }, { root.get_project_root() })
  end)
end)
