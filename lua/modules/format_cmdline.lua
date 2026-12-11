-- This plugin formats long shell commands into multiple lines with proper indentation

local M = {}

-- Operators that end a word, longest first. A redirect keeps its descriptor and target descriptor (2>&1).
local redirects =
  { "^%d*>&%d+", "^%d*>&%-", "^&>>", "^&>", "^%d*>>", "^%d*>", "^<<<", "^<<%-?", "^%d*<" }
local separators = { "&&", "||", "|", ";", "&" }

-- The end of the word starting at i: quoted parts and backslash escapes belong to it, whitespace and operators don't.
local function word_end(line, i)
  local quote
  while i <= #line do
    local char = line:sub(i, i)
    if char == "\\" and quote ~= "'" then
      i = i + 1
    elseif quote then
      if char == quote then
        quote = nil
      end
    elseif char == '"' or char == "'" then
      quote = char
    elseif char:match("[%s|>&<;]") then
      return i - 1
    end
    i = i + 1
  end
  return #line
end

-- Split a shell command line into tokens: "flag", "argument", "redirect" or "separator".
local function tokenize_command(line)
  local tokens = {}
  local i = 1

  local function add(type, value)
    table.insert(tokens, { type = type, value = value })
    i = i + #value
  end

  local function operator()
    for _, pattern in ipairs(redirects) do
      local match = line:match(pattern, i)
      if match then
        return "redirect", match
      end
    end
    for _, separator in ipairs(separators) do
      if line:sub(i, i + #separator - 1) == separator then
        return "separator", separator
      end
    end
  end

  while i <= #line do
    if line:match("^%s", i) then
      i = i + 1
    else
      local type, value = operator()
      if not type then
        value = line:sub(i, word_end(line, i))
        type = value:sub(1, 1) == "-" and "flag" or "argument"
      end
      add(type, value)
    end
  end

  return tokens
end

-- One flag (with its value), redirect or pipe stage per line: 4 spaces of indent, backslash continuations.
-- A pipe stage keeps its flags on its line.
local function format_tokens(tokens)
  local indent = "    "
  local lines = {}
  local current = ""
  local in_pipeline = false

  local function append(value)
    current = current:match("^%s*$") and current .. value or current .. " " .. value
  end

  local function continue_with(value)
    table.insert(lines, current .. " \\")
    current = indent .. value
  end

  local i = 1
  while i <= #tokens do
    local type, value = tokens[i].type, tokens[i].value
    if type == "separator" and (value == ";" or value == "&") then
      -- The command ends here; the next one starts at the margin
      table.insert(lines, value == "&" and current .. " &" or current)
      current, in_pipeline = "", false
    elseif type == "separator" then
      continue_with(value)
      in_pipeline = value == "|"
    elseif type == "redirect" and value:match("&[%d-]+$") then
      append(value)
    elseif type == "redirect" and not in_pipeline then
      continue_with(value)
    elseif type == "flag" and not in_pipeline and current ~= "" then
      continue_with(value)
      if tokens[i + 1] and tokens[i + 1].type == "argument" and not value:find("=") then
        i = i + 1
        append(tokens[i].value)
      end
    else
      append(value)
    end
    i = i + 1
  end

  if current ~= "" then
    table.insert(lines, current)
  end
  return table.concat(lines, "\n")
end

-- Main formatting function
-- Takes a shell command line and returns formatted multi-line version
function M.format_command_line(line)
  -- Remove leading/trailing whitespace
  line = line:match("^%s*(.-)%s*$") or ""

  if line == "" then
    return line
  end

  -- Check if line is already formatted (contains backslash continuation)
  if line:find(" \\") then
    -- Already formatted, return as-is or could implement reformatting
    return line
  end

  -- Tokenize the command line
  local tokens = tokenize_command(line)

  -- Format tokens into multiple lines
  return format_tokens(tokens)
end

-- Format current line in normal mode
local function format_current_line()
  local line_num = vim.api.nvim_win_get_cursor(0)[1]
  local line = vim.api.nvim_buf_get_lines(0, line_num - 1, line_num, false)[1]

  local formatted = M.format_command_line(line)

  -- Replace current line with formatted version
  local formatted_lines = vim.split(formatted, "\n")
  vim.api.nvim_buf_set_lines(0, line_num - 1, line_num, false, formatted_lines)

  -- Position cursor at the end of the formatted text
  local last_line = line_num - 1 + #formatted_lines
  local last_col = #formatted_lines[#formatted_lines]
  vim.api.nvim_win_set_cursor(0, { last_line, last_col })
end

-- Format selected text in visual mode
local function format_visual_selection()
  -- Get visual selection range
  local start_pos = vim.fn.getpos("'<")
  local end_pos = vim.fn.getpos("'>")
  local start_line = start_pos[2]
  local end_line = end_pos[2]

  -- Get selected lines
  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
  local selected_text = table.concat(lines, " ")

  -- Format the selected text
  local formatted = M.format_command_line(selected_text)

  -- Replace selection with formatted version
  local formatted_lines = vim.split(formatted, "\n")
  vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, formatted_lines)
end

-- Setup function to register commands
function M.setup()
  -- Only register commands if vim is available (running in Neovim)
  if vim and vim.api then
    -- Register the FormatCommandLine command
    vim.api.nvim_create_user_command("FormatCommandLine", function(opts)
      if opts.range > 0 then
        -- Visual mode
        format_visual_selection()
      else
        -- Normal mode
        format_current_line()
      end
    end, {
      range = true,
      desc = "Format shell command line into multiple lines with proper indentation",
    })
  end
end

return M
