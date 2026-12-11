local format = require("modules.format_cmdline").format_command_line

describe("format_command_line", function()
  local function check(line, expected)
    assert.are.equal(table.concat(expected, "\n"), format(line))
  end

  it("puts each flag and its value on a continued line", function()
    check(
      "curl -s --max-time 5 --fail url",
      { "curl \\", "    -s \\", "    --max-time 5 \\", "    --fail url" }
    )
  end)

  it("finishes on 2>&1 and keeps it whole", function()
    check("make all 2>&1", { "make all 2>&1" })
  end)

  it("finishes on a trailing &", function()
    check("sleep 5 &", { "sleep 5 &" })
  end)

  it("starts the command after a ; or & on its own line", function()
    check("a; b & c", { "a", "b &", "c" })
  end)

  it("continues the line before && and |", function()
    check("a x && b | grep -v y", { "a x \\", "    && b \\", "    | grep -v y" })
  end)

  it("continues the line before a redirect", function()
    check("a x >> out", { "a x \\", "    >> out" })
  end)

  it("keeps quoted operators and spaces inside their word", function()
    check([[echo "a  & b; c" --x="p | q"]], { [[echo "a  & b; c" \]], [[    --x="p | q"]] })
  end)

  it("gives shell the same commands", function()
    for _, line in ipairs({
      "printf '%s\\n' a b | sort -r && echo done 2>&1",
      "printf x >/dev/null; echo ok --flag=1",
    }) do
      local before = vim.system({ "bash", "-c", line }, { text = true }):wait()
      local after = vim.system({ "bash", "-c", format(line) }, { text = true }):wait()
      assert.are.equal(before.stdout, after.stdout)
      assert.are.equal(before.code, after.code)
    end
  end)

  it("leaves blank and already formatted lines alone", function()
    check("   ", { "" })
    check("a \\", { "a \\" })
  end)
end)
