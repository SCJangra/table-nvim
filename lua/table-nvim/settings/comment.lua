local parser = require('table-nvim.settings.parser')
local TableNode = require('table-nvim.table_node')

local ts = vim.treesitter

local PREFIX = '<!-- table-nvim:'
local SUFFIX = '-->'

---`<!-- table-nvim: ... -->` right above a table.
---@class (exact) SettingsComment
---@field node TSNode The `html_block` node of the comment.
---@field text string The settings, without the comment markers.
---@field row number The 0-based buffer line of the first character of `text`.
---@field col number The 0-based byte column of the first character of `text`.
local SettingsComment = {}

---@diagnostic disable-next-line: inject-field
SettingsComment.__index = SettingsComment

---Settings comment from a node, if it is one.
---@param node TSNode?
---@return SettingsComment?
function SettingsComment:from_node(node)
  if not node or node:type() ~= 'html_block' then return nil end

  local text = ts.get_node_text(node, 0)
  if text:sub(1, #PREFIX) ~= PREFIX then return nil end

  local inner = text:sub(#PREFIX + 1, text:find(SUFFIX, #PREFIX + 1, true) - 1)
  local leading = inner:match('^%s*')
  local _, newlines = leading:gsub('\n', '')
  local row, col = node:start()

  local m = {
    node = node,
    text = vim.trim(inner),
    row = row,
    col = col + #PREFIX + #leading,
  }

  if newlines > 0 then
    m.row = row + newlines
    m.col = #leading:match('[^\n]*$')
  end

  return setmetatable(m, self)
end

---Settings comment of a table.
---@param root TSNode The root node of a table.
---@return SettingsComment?
function SettingsComment:from_table(root)
  local comment = self:from_node(root:prev_named_sibling())

  if not comment or not comment:is_above(root) then return nil end

  return comment
end

---Is the comment right above the table.
---@param root TSNode The root node of a table.
---@return boolean
function SettingsComment:is_above(root)
  return self.node:end_() == root:start()
end

---Table below the comment.
---@return TSNode?
function SettingsComment:get_table()
  local root = self.node:next_named_sibling()

  if not root or not TableNode.is_root(root) or not self:is_above(root) then return nil end

  return root
end

---Parse the settings.
---@return Command[]? commands The commands, or `nil` if the settings are not valid.
---@return ParseError? error Why the settings are not valid.
function SettingsComment:parse()
  return parser.parse(self.text)
end

---Format an error with its buffer line.
---@param err ParseError An error returned by `parse`.
---@return string
function SettingsComment:format_error(err)
  local before = self.text:sub(1, err.token.pos - 1)
  local _, line_offset = before:gsub('\n', '')
  local col = #before:match('[^\n]*$')

  if line_offset == 0 then col = self.col + col end

  local row = self.row + line_offset
  local line = vim.api.nvim_buf_get_lines(0, row, row + 1, true)[1]

  return 'table-nvim: invalid table settings\n' .. err:format(line, row + 1, col)
end

return SettingsComment
