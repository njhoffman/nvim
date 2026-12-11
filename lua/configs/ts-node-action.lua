-- https://github.com/Wansmer/sibling-swap.nvim

local actions = require("ts-node-action.actions")
local helpers = require("ts-node-action.helpers")

local toggle_boolean = function(boolean_pair_override)
  local boolean_pair =
    vim.tbl_deep_extend("force", { ["and"] = "or", ["or"] = "and" }, boolean_pair_override or {})
  local function action(node)
    return boolean_pair[helpers.node_text(node)] or helpers.node_text(node)
  end
  return { { action, name = "Toggle Boolean" } }
end

local swap_quotes = function(node)
  local helpers = require("ts-node-action.helpers")
  local text = helpers.node_text(node)
  local wrapped = string.gsub(text, [[(["'])]], function(s)
    if s == "'" then
      return '"'
    elseif s == '"' then
      return "'"
    end
  end)

  return { wrapped }
end

local ruby_actions = require("ts-node-action.filetypes.ruby")
ruby_actions["string"] = swap_quotes

local javascript_actions = require("ts-node-action.filetypes.javascript")
javascript_actions["update_expression"] = function(node)
  local default_increment_operators = {
    ["++"] = "+=1",
    ["+=1"] = "++",
    ["--"] = "-=1",
    ["-=1"] = "--",
  }
  local replacement = {}
  for child, _ in node:iter_children() do
    local text = helpers.node_text(child)
    if default_increment_operators[text] then
      table.insert(replacement, default_increment_operators[text])
    else
      table.insert(replacement, text)
    end
  end
  return table.concat(replacement, "")
end
javascript_actions["augmented_assignment_expression"] = function(node)
  local default_increment_operators = {
    ["+="] = "++",
    ["-="] = "--",
  }
  local replacement = {}
  for child, _ in node:iter_children() do
    local text = helpers.node_text(child)
    if default_increment_operators[text] then
      table.insert(replacement, default_increment_operators[text])
    else
      table.insert(replacement, text)
    end
  end
  return table.concat(replacement, " ")
end

require("ts-node-action").setup({
  ["*"] = { ["boolean_operator"] = toggle_boolean() },
  -- ["*"] = require "ts-node-action.filetypes.global",
  lua = require("ts-node-action.filetypes.lua"),
  json = require("ts-node-action.filetypes.json"),
  julia = require("ts-node-action.filetypes.julia"),
  yaml = require("ts-node-action.filetypes.yaml"),
  ruby = ruby_actions,
  eruby = ruby_actions,
  python = require("ts-node-action.filetypes.python"),
  php = require("ts-node-action.filetypes.php"),
  rust = require("ts-node-action.filetypes.rust"),
  html = require("ts-node-action.filetypes.html"),
  javascript = javascript_actions,
  javascriptreact = javascript_actions,
  typescript = javascript_actions,
  typescriptreact = javascript_actions,
  svelte = require("ts-node-action.filetypes.javascript"),
  sql = require("ts-node-action.filetypes.sql"),
  r = require("ts-node-action.filetypes.r"),
})

local trigger_key = "+" -- T
require("lib.mapper").map(
  "n",
  trigger_key,
  require("ts-node-action").node_action,
  { desc = "Trigger node action" }
)
