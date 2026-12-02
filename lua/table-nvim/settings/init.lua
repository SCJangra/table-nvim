local SettingsComment = require('table-nvim.settings.comment')
local ParseError = require('table-nvim.settings.parser.error')
local TableNode = require('table-nvim.table_node')

local M = {}

M.Comment = SettingsComment

---Table of a node, or of its settings comment.
---@param node TSNode?
---@return TSNode?
function M.find_table(node)
  local root = TableNode.get_root(node)
  if root then return root end

  local comment = SettingsComment:from_node(node)
  return comment and comment:get_table()
end

---Merge every command into the first command of its kind.
---@param commands Command[]
---@return Command[]
function M.build(commands)
  local built, by_kind = {}, {}

  for _, command in ipairs(commands) do
    local kind = getmetatable(command)

    if by_kind[kind] then
      by_kind[kind]:merge(command)
    else
      by_kind[kind] = command
      table.insert(built, command)
    end
  end

  return built
end

---Build the settings and apply them in order.
---@param t MdTable The table.
---@param commands Command[] The settings of the table.
---@return ParseError? error Why a command could not be applied.
function M.apply(t, commands)
  local ok, err = pcall(function()
    for _, command in ipairs(M.build(commands)) do command:apply(t) end
  end)

  if ok then return nil end

  -- Not a settings error, rethrow
  if getmetatable(err) ~= ParseError then error(err, 0) end

  return err
end

return M
