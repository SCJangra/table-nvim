local utils = require('table-nvim.utils')

local tbl_node = 'pipe_table'

local tbl_cell = 'pipe_table_cell'
local tbl_delimiter_cell = 'pipe_table_delimiter_cell'

local tbl_header = 'pipe_table_header'
local tbl_delimiter_row = 'pipe_table_delimiter_row'
local tbl_row = 'pipe_table_row'

local tbl_align_left = 'pipe_table_align_left'
local tbl_align_right = 'pipe_table_align_right'

local tbl_node_len = #tbl_node

local M = {}

---Is the node the root of a table.
---Treesitter reads rows like `|   |` as a delimiter row and starts a bogus table there, so the
---delimiter row must have a `-` in every cell and as many cells as the header.
---@param node TSNode The node to check.
---@return boolean
function M.is_root(node)
  if node:type() ~= tbl_node then return false end

  local header, delimiter = M.first_rows(node)
  if not header or not delimiter then return false end

  for _, cell in utils.iter_named_children(delimiter) do
    if not vim.treesitter.get_node_text(cell, 0):find('-', 1, true) then return false end
  end

  return header:named_child_count() == delimiter:named_child_count()
end

---Is the node part of a table.
---@param node TSNode The node to check.
---@return boolean
function M.is_node(node)
  return node:type():sub(1, tbl_node_len) == tbl_node
end

---Is the node a cell.
---@param node TSNode The node to check.
---@return boolean
function M.is_cell(node)
  local type = node:type()
  return type == tbl_cell or type == tbl_delimiter_cell
end

---Is the node a row.
---@param node TSNode The node to check.
---@return boolean
function M.is_row(node)
  local type = node:type()
  return type == tbl_header or type == tbl_delimiter_row or type == tbl_row
end

---Is the node an alignment node.
---@param node TSNode The node to check.
---@return boolean
function M.is_align(node)
  local type = node:type()
  return type == tbl_align_left or type == tbl_align_right
end

---Header and delimiter row of a table. Not always children 0 and 1 (block quotes add nodes).
---@param root TSNode The root node of a table.
---@return TSNode? header
---@return TSNode? delimiter
function M.first_rows(root)
  local header

  for _, child in utils.iter_named_children(root) do
    local type = child:type()
    if type == tbl_header then header = child end
    if type == tbl_delimiter_row then return header, child end
  end

  return header, nil
end

---Root of the table the node is in.
---@param node TSNode? A node within a markdown table.
---@return TSNode?
function M.get_root(node)
  if node == nil or not M.is_node(node) then return nil end

  while node and not M.is_root(node) do
    node = node:parent()
  end

  return node
end

---Root of the table under the cursor.
---@return TSNode?
function M.get_cursor_root()
  return M.get_root(utils.get_node())
end

---Nearest named sibling that is part of the table.
---@param node TSNode
---@param direction Direction
---@return TSNode?
function M.named_sibling(node, direction)
  local sibling = direction:sibling(node)

  while sibling and not M.is_node(sibling) do
    sibling = direction:sibling(sibling)
  end

  return sibling
end

return M
