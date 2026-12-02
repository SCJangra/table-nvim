local api = vim.api

local TableNode = require('table-nvim.table_node')
local MdTable = require('table-nvim.md_table')
local C = require('table-nvim.constants')
local Direction = require('table-nvim.direction')

local M = {}

---Insert a new column next to the current column.
---@param direction Direction `Backward` to insert it on the left, `Forward` on the right.
function M.insert_column(direction)
  local root = TableNode.get_cursor_root()
  if not root then return end

  local t = MdTable:new(root)

  t:insert_column_at(direction:insert_index(t.cursor_col))

  t:render()
end

function M.insert_column_left() M.insert_column(Direction.Backward) end

function M.insert_column_right() M.insert_column(Direction.Forward) end

---Insert a new row next to the current row.
---@param direction Direction `Backward` to insert it above, `Forward` below.
function M.insert_row(direction)
  local root = TableNode.get_cursor_root()
  if not root then return end

  local t = MdTable:new(root)

  local index = t:insert_row_at(direction:insert_index(t.cursor_row))

  t:render_row(index)
end

function M.insert_row_up() M.insert_row(Direction.Backward) end

function M.insert_row_down() M.insert_row(Direction.Forward) end

---Insert a new table on an empty line, or below the current line or table.
---@param pipes boolean Whether the table is surrounded by pipes.
function M.insert_new_table(pipes)
  local root = TableNode.get_cursor_root()
  local lines = MdTable.template(pipes)

  if root then
    local last = root:end_() - 1
    table.insert(lines, 1, '')
    api.nvim_buf_set_lines(0, last + 1, last + 1, true, lines)
    return
  end

  local row = api.nvim_win_get_cursor(0)[1] - 1

  if api.nvim_get_current_line():match('^%s*$') then
    api.nvim_buf_set_lines(0, row, row + 1, true, lines)
    return
  end

  table.insert(lines, 1, '')
  api.nvim_buf_set_lines(0, row + 1, row + 1, true, lines)
end

function M.insert_table() M.insert_new_table(true) end

function M.insert_table_alt() M.insert_new_table(false) end

function M.delete_current_column()
  local root = TableNode.get_cursor_root()
  if not root then return end

  local t = MdTable:new(root)
  t:delete_current_column()
  t:render()
end

---Swap the current column with the one next to it.
---@param direction Direction `Backward` to swap it with the column on the left, `Forward` on the right.
function M.move_column(direction)
  local root = TableNode.get_cursor_root()
  if not root then return end

  local t = MdTable:new(root)
  local first = t.cursor_col
  local second = first + direction.step

  if second < 1 or second > #t.cols then return end

  t:swap_columns(first, second)
  t:render()
  t:move_cursor_to(t.cursor_row, second)
end

function M.move_column_left() M.move_column(Direction.Backward) end

function M.move_column_right() M.move_column(Direction.Forward) end

---Swap the current row with the one next to it.
---@param direction Direction `Backward` to swap it with the row above, `Forward` below.
function M.move_row(direction)
  local root = TableNode.get_cursor_root()
  if not root then return end

  -- Body rows only
  local first = root:start() + C.DELIMITER_ROW
  local last = root:end_() - 1

  local cursor = api.nvim_win_get_cursor(0)
  local row = cursor[1] - 1
  local other = row + direction.step

  if row < first or other < first or other > last then return end

  local top = math.min(row, other)
  local lines = api.nvim_buf_get_lines(0, top, top + 2, true)
  lines[1], lines[2] = lines[2], lines[1]
  api.nvim_buf_set_lines(0, top, top + 2, true, lines)

  api.nvim_win_set_cursor(0, { other + 1, cursor[2] })
end

function M.move_row_up() M.move_row(Direction.Backward) end

function M.move_row_down() M.move_row(Direction.Forward) end

return M
