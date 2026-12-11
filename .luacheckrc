cache = true

std = luajit
codes = true

self = false

ignore = {
  "631",  -- max_line_length
}

-- Global objects defined by the C code
globals = {
  "vim",
  -- plugin APIs, set when the plugin loads
  "Snacks",
  "MiniAnimate",
  "MiniComment",
  "MiniFiles",
  "MiniJump2d",
  "MiniOperators",
  "MiniSplitjoin",
}
