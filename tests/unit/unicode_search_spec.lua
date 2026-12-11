describe("unicode.search", function()
  local search
  local data, config, saved, dir

  before_each(function()
    config = require("modules.unicode.config")
    saved = { data_dir = config.data_dir, use_cache = config.use_cache }
    dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    vim.uv.fs_copyfile(
      vim.fn.getcwd() .. "/tests/fixtures/UnicodeData_sample.txt",
      dir .. "/UnicodeData.txt"
    )
    config.data_dir, config.use_cache = dir, false
    data = require("modules.unicode.data")
    data.clear()
    search = require("modules.unicode.search")
  end)

  after_each(function()
    config.data_dir, config.use_cache = saved.data_dir, saved.use_cache
    data.clear()
    vim.fn.delete(dir, "rf")
  end)

  local function codepoints(query)
    return vim.tbl_map(function(result)
      return tonumber(result.dec)
    end, search.find_unicode_by(query))
  end

  describe("find_unicode_by", function()
    it("finds characters by name substring, sorted by code point", function()
      assert.are.same({ 0x41, 0x61, 0xE4 }, codepoints("LATIN"))
    end)

    it("ignores case", function()
      assert.are.same({ 0x2603 }, codepoints("snowman"))
    end)

    it("finds nothing for an unknown name", function()
      assert.are.same({}, codepoints("NO SUCH CHARACTER"))
    end)

    it("returns an empty table for empty input", function()
      local notify = vim.notify
      vim.notify = function() end
      assert.are.same({}, search.find_unicode_by(""))
      vim.notify = notify
    end)

    it("finds by decimal and by hex code point", function()
      assert.are.same({ 65 }, codepoints("65"))
      assert.are.same({ 0x41 }, codepoints("U+0041"))
    end)

    it("fills in the fields of a result", function()
      local result = search.find_unicode_by("SNOWMAN")[1]
      assert.are.equal("\u{2603}", result.glyph)
      assert.is_truthy(result.name:find("SNOWMAN", 1, true))
      assert.is_not_nil(result.hex)
    end)
  end)

  describe("get_html_entity", function()
    it("returns named entity for known codepoints", function()
      local html_entities = require("modules.unicode.html_entities")
      -- &amp; is 0x26
      if html_entities[0x26] then
        local result = search.get_html_entity(0x26, false)
        assert.is_true(result:find("&") ~= nil)
      end
    end)

    it("generates numeric entity for valid range", function()
      -- ASCII printable character without named entity
      local result = search.get_html_entity(0x41, false)
      -- Should be &#x41; (numeric fallback for 'A')
      if not result:find("&%w") then
        assert.are.equal("&#x41;", result)
      end
    end)

    it("returns empty for surrogate range", function()
      local result = search.get_html_entity(0xD800, false)
      assert.are.equal("", result)
    end)

    it("returns empty for disallowed control chars", function()
      -- 0x01 is a control char not in the allowed set (9, 10, 13)
      local result = search.get_html_entity(0x01, false)
      assert.are.equal("", result)
    end)

    it("allows tab, newline, carriage return", function()
      assert.is_true(search.get_html_entity(9, false) ~= "")
      assert.is_true(search.get_html_entity(10, false) ~= "")
      assert.is_true(search.get_html_entity(13, false) ~= "")
    end)
  end)
end)
