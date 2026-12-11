-- the defaults take a theme from Telescope, which the unit tests do not load
package.preload["telescope.themes"] = package.preload["telescope.themes"]
  or function()
    return {
      get_dropdown = function()
        return {}
      end,
    }
  end

describe("devdocs2", function()
  local fs = require("modules.devdocs2.fs")
  local list = require("modules.devdocs2.list")
  local read_registry, read_lockfile

  before_each(function()
    vim.dbglog = function() end
    read_registry, read_lockfile = fs.read_registry, fs.read_lockfile
    fs.read_lockfile = function()
      return {}
    end
  end)

  after_each(function()
    fs.read_registry, fs.read_lockfile = read_registry, read_lockfile
  end)

  it("lists nothing when there is no registry", function()
    fs.read_registry = function() end
    assert.are.same({}, (list.get_non_installed_registry()))
    assert.are.same({}, (list.get_installed_registry()))
    assert.are.same({}, (list.get_updatable_registry()))
    assert.are.same({}, list.get_doc_variants("c"))
  end)

  it("keeps its files under the configured directory", function()
    local config = require("modules.devdocs2.config")
    config.setup({ dir_path = "/tmp/devdocs-spec" })
    assert.are.equal("/tmp/devdocs-spec/registry.json", tostring(config.paths.registry))
    assert.are.equal("/tmp/devdocs-spec/docs", tostring(config.paths.docs_dir))
    assert.is_nil(read_registry())
  end)

  it("takes only versions of a doc as its variants", function()
    fs.read_registry = function()
      return { { slug = "c" }, { slug = "cpp" }, { slug = "python~3.12" }, { slug = "python~2.7" } }
    end
    assert.are.same({ "c" }, list.get_doc_variants("c"))
    assert.are.same({ "python-3.12", "python-2.7" }, list.get_doc_variants("python"))
    assert.are.same({}, list.get_doc_variants(""))
  end)
end)
