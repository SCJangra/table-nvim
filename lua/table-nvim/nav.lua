local ts = vim.treesitter
local api = vim.api

local utils = require('table-nvim.utils')
local TableNode = require('table-nvim.table_node')
local conf = require('table-nvim.config')
local Direction = require('table-nvim.direction')

local M = {}

---Target cell at the end of a row or the table.
---@param root TSNode The root node of the table.
---@param node TSNode The node under the cursor.
---@param row number Row index of the cursor.
---@param col number Column index of the cursor.
---@param direction Direction
---@return TSNode
function M.cell_past_edge(root, node, row, col, direction)
  local edge_column = TableNode.is_cell(node)
  local edge_row = not ts.is_in_node_range(root, row + direction.step, col)

  local function wrap_around()
    local first_row = direction:first_child(root)
    return first_row and direction:first_child(first_row) or node
  end

  if edge_column and edge_row then return wrap_around() end

  if edge_column then
    local parent_row = node:parent()
    if not parent_row then return node end

    local next_row = TableNode.named_sibling(parent_row, direction)
    if not next_row then return node end

    return direction:first_child(next_row) or node
  end

  -- On a `|` in the last row
  if edge_row then
    for c in node:iter_children() do
      if ts.is_in_node_range(c, row, col) then return direction:sibling(c) or wrap_around() end
    end
  end

  return node
end

---Target cell when `node` has a sibling.
---@param node TSNode The node under the cursor.
---@param sibling TSNode The sibling of `node` in the direction.
---@param row number Row index of the cursor.
---@param col number Column index of the cursor.
---@param direction Direction
---@return TSNode
function M.cell_towards(node, sibling, row, col, direction)
  if row == sibling:start() then return sibling end

  for c in node:iter_children() do
    if ts.is_in_node_range(c, row, col) then
      return direction:sibling(c) or direction:first_child(sibling) or node
    end
  end

  return node
end

---Find the cell to move to.
---@param node TSNode The node under the cursor.
---@param row number Row index of the cursor.
---@param col number Column index of the cursor.
---@param direction Direction
---@return TSNode
function M.find_cell(node, row, col, direction)
  local root = TableNode.get_root(node)
  if not root then return node end

  if TableNode.is_align(node) then node = node:parent() or node end

  -- Treesitter returns the table at column 0 of a table without pipes
  if node == root then node = root:named_descendant_for_range(row, col, row, col + 1) or node end

  local sibling = direction:sibling(node)
  if sibling then return M.cell_towards(node, sibling, row, col, direction) end

  return M.cell_past_edge(root, node, row, col, direction)
end

---Move the cursor to the next cell.
---@param direction Direction
function M.move(direction)
  local pos = api.nvim_win_get_cursor(0)
  pos[1] = pos[1] - 1 -- Change to 0 based indexing.

  local node = utils.get_node { pos = pos }
  if not node or not TableNode.is_node(node) then return end

  local cell = M.find_cell(node, pos[1], pos[2], direction)
  if not cell then return end

  local row, col = cell:start()

  api.nvim_win_set_cursor(0, { row + 1, col })
end

function M.move_next() M.move(Direction.Forward) end

function M.move_prev() M.move(Direction.Backward) end

---Return command if the node is a table, otherwise return the key.
---@param key string The key of the mapping.
---@param command string The command for the mapping.
---@return string
function M.key_or_command(key, command)
  local node = utils.get_node()
  if not node or not TableNode.is_node(node) then return key end

  return command
end

function M.next()
  return M.key_or_command(conf.get_config().mappings.next, '<CMD>lua require("table-nvim.nav").move_next()<CR>')
end

function M.prev()
  return M.key_or_command(conf.get_config().mappings.prev, '<CMD>lua require("table-nvim.nav").move_prev()<CR>')
end

return M
