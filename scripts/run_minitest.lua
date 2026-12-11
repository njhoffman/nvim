-- Runs the mini.test cases in tests/integration and exits 1 when any of them fails.
-- Usage: nvim --headless --noplugin -u tests/minimal_init.lua -l scripts/run_minitest.lua [DIR]

local ok, MiniTest = pcall(require, "mini.test")
if not ok then
  print("Error: mini.test not found")
  os.exit(1)
end

local root = vim.fs.dirname(vim.fs.dirname(vim.fs.abspath(debug.getinfo(1, "S").source:sub(2))))
local test_dir = arg[1] or (root .. "/tests/integration")
local timeout_ms = 60000

MiniTest.setup({
  collect = {
    find_files = function()
      return vim.fn.globpath(test_dir, "test_*.lua", true, true)
    end,
    emulate_busted = false,
  },
  execute = {
    reporter = MiniTest.gen_reporter.stdout({ group_depth = 2, quit_on_finish = false }),
  },
})

print("Running integration tests from: " .. test_dir)
MiniTest.run()

-- run() only queues the cases
local finished = vim.wait(timeout_ms, function()
  return not MiniTest.is_executing()
end, 20)

local cases = MiniTest.current.all_cases or {}
local failed = 0
for _, case in ipairs(cases) do
  if not (case.exec and case.exec.state:find("^Pass")) then
    failed = failed + 1
  end
end

print(("\nTests: %d total, %d failed"):format(#cases, failed))
if not finished then
  print(("Timeout: not finished within %d s"):format(timeout_ms / 1000))
end
os.exit((finished and #cases > 0 and failed == 0) and 0 or 1)
