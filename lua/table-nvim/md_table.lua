local C = require('table-nvim.constants')
local CellType = require('table-nvim.cell_type')
local ColAlign = require('table-nvim.col_align')
local utils = require('table-nvim.utils')
local TableNode = require('table-nvim.table_node')
local conf = require('table-nvim.config')

local api, ts, fn = vim.api, vim.treesitter, vim.fn

local ns = api.nvim_create_namespace('table-nvim')

---@class (exact) MdTableCell
---@field type CellType The type of this cell.
---@field text string Text of this cell.

---@class (exact) MdTableColInfo Information about a column in the table, including the delimiter (`|`) columns.
---@field max_width number Text width of the column.
---@field alignment ColAlign How to align this column.
---@field sort_order SortOrder? The order this column is sorted in, if the table is sorted by it.

---@class (exact) MdTable Information about a markdown table.
---@field rows MdTableCell[][] Rows in this table.
---@field start number Index of the first row in the table.
---@field end_ number Index of the last row in the table.
---@field indent number Indentation of the table.
---@field cursor_col number The current column position of the cursor.
---@field cursor_row number The current row position of the cursor.
---@field cols MdTableColInfo[] Information about all columns in the table.
---@field root TSNode? The root node of the table, or `nil` for a `template`.
---@field pipes boolean Whether the table is surrounded by pipes.
---@field indent_text string[] Indent text for each row.
local MdTable = {}

---@diagnostic disable-next-line: inject-field
MdTable.__index = MdTable

---@param root TSNode The root node of a table.
---@return MdTable
function MdTable:new(root)
  assert(TableNode.is_root(root), 'not a table root node')

  local cursor_pos = api.nvim_win_get_cursor(0)
  local cursor_row, cursor_col = cursor_pos[1] - 1, cursor_pos[2]

  local start = root:start()
  local end_ = root:end_()
  local indent = 0
  local cols = {}
  local rows = {}
  local cursor_col_index = nil
  local cursor_row_index = nil
  local pipes = false
  local indent_text = {}

  -- Without outer pipes, padding of the first cell looks like indentation. The delimiter row is
  -- never padded, so use it as the limit (its node starts at column 0, its first child doesn't).
  local indent_limit = math.huge
  local _, delimiter = TableNode.first_rows(root)
  local first = delimiter and delimiter:child(0)
  if first then indent_limit = select(2, first:start()) end

  for _, row in utils.iter_named_children(root) do
    if not TableNode.is_row(row) then goto continue end

    local r = #rows + 1

    rows[r] = {}

    local y, x = row:start()
    x = math.min(x, indent_limit)
    indent = math.max(x, indent)

    if r == 1 and row:child(0):type() == '|' then pipes = true end

    -- Preserve indent text
    local t = api.nvim_buf_get_text(0, y, 0, y, x, {})
    indent_text[r] = table.concat(t)

    for c, col in utils.iter_named_children(row) do
      cols[c] = cols[c] or {}

      local text = ts.get_node_text(col, 0):match('^%s*(.-)%s*$')
      local width = fn.strwidth(text)
      ---@type CellType
      local type = CellType.Text
      if r == C.DELIMITER_ROW then type = CellType.from_delimiter(text) end

      -- Set the current column position of the cursor in the table.
      local end_row, end_col = col:end_()
      if not cursor_col_index and cursor_row == end_row and cursor_col < end_col then
        cursor_row_index, cursor_col_index = r, c
      end

      if r == 1 then
        cols[c].max_width = width
      elseif r == C.DELIMITER_ROW then
        cols[c].alignment = type.align
      else
        cols[c].max_width = math.max(width, cols[c].max_width or 0)
      end

      rows[r][c] = { type = type, text = text }
    end
    ::continue::
  end

  -- Fill short rows
  for r, row in ipairs(rows) do MdTable:extend_row_to(row, #cols, r) end

  -- Room for the delimiter, like `:-:`
  for c, cell in ipairs(rows[C.DELIMITER_ROW] or {}) do
    cols[c].max_width = math.max(cell.type.min_width, cols[c].max_width or 0)
  end

  ---@type MdTable
  local m = {
    start = start,
    end_ = end_,
    indent = indent,
    cols = cols,
    rows = rows,
    cursor_col = cursor_col_index or #cols,
    cursor_row = cursor_row_index or #rows,
    root = root,
    pipes = pipes,
    indent_text = indent_text,
  }

  return setmetatable(m, self)
end

---Lines of a new empty table.
---@param pipes boolean Whether the table is surrounded by pipes.
---@return string[]
---@diagnostic disable-next-line: inject-field
function MdTable.template(pipes)
  local header = { { type = CellType.Text, text = 'Column1' }, { type = CellType.Text, text = 'Column2' } }
  local delimiter = { { type = CellType.Delimiter, text = '-' }, { type = CellType.Delimiter, text = '-' } }
  local row = { { type = CellType.Text, text = 'x' }, { type = CellType.Text, text = 'x' } }
  local col = { max_width = fn.strwidth('Column1'), alignment = ColAlign.None }

  ---@type MdTable
  local m = {
    start = 0,
    end_ = 0,
    indent = 0,
    cols = { col, vim.deepcopy(col) },
    rows = { header, delimiter, row },
    cursor_col = 1,
    cursor_row = 1,
    pipes = pipes,
    indent_text = { '', '', '' },
  }

  return (setmetatable(m, MdTable):generate_rows())
end

---Generate an array of formatted rows.
---@return string[] lines The rows.
---@return number[] offsets The 0-based byte column where each header cell starts.
function MdTable:generate_rows()
  local lines, offsets = {}, {}

  for index = 1, #self.rows do
    local line, cells = self:generate_row(index)
    lines[index] = line
    if index == 1 then offsets = cells end
  end

  return lines, offsets
end

---Generate a single formatted row.
---@param index number The index of the row to generate.
---@return string line The row.
---@return number[] offsets The 0-based byte column where each cell starts in `line`.
function MdTable:generate_row(index)
  local padd = conf.get_config().padd_column_separators
  local line = {}
  local length = 0
  local offsets = {}
  local row = self.rows[index]
  local indent_text = self.indent_text[index]

  local function add(text)
    table.insert(line, text)
    length = length + #text
  end

  add(indent_text)
  add(string.rep(' ', self.indent - #indent_text))

  if self.pipes then add(padd and '| ' or '|') end

  for c = 1, #row do
    if c > 1 then add(padd and ' | ' or '|') end

    offsets[c] = length
    add(row[c].type:format(row[c].text, self.cols[c]))
  end

  if self.pipes then add(padd and ' |' or '|') end

  return table.concat(line), offsets
end

---Extend a row (to a given length) by inserting new cells at the end.
---@param row MdTableCell[] The row to extend.
---@param len number The length to extend to.
---@param index number The index of the row in the table.
function MdTable:extend_row_to(row, len, index)
  for c = #row + 1, len do
    if index == C.DELIMITER_ROW then
      row[c] = { type = CellType.Delimiter, text = '-' }
    else
      row[c] = { type = CellType.Text, text = ' ' }
    end
  end
end

---Generate a new cell for the given row and column index.
---@param row_index number
---@param col_index number
---@return MdTableCell
function MdTable:gen_cell_for(row_index, col_index)
  local cell_delimiter = { text = '-', type = CellType.Delimiter }
  local cell_x = { text = 'x', type = CellType.Text }
  local cell_space = { text = ' ', type = CellType.Text }

  if row_index == C.DELIMITER_ROW then return cell_delimiter end
  if row_index == 1 or col_index == 1 or col_index == #self.cols + 1 then return cell_x end
  return cell_space
end

---Insert a column to the table at the given index.
---@param index number The index at which to add the column.
function MdTable:insert_column_at(index)
  for i, row in ipairs(self.rows) do
    self:extend_row_to(row, index - 1, i)

    local cell = self:gen_cell_for(i, index)

    table.insert(row, index, cell)
  end

  local cell = self:gen_cell_for(1, index)

  local col_info = { max_width = fn.strwidth(cell.text), alignment = ColAlign.None }

  table.insert(self.cols, index, col_info)
end

---Insert a row at the given index.
---@param index number The index at which to insert the column.
function MdTable:insert_row_at(index)
  if index <= C.DELIMITER_ROW then index = C.DELIMITER_ROW + 1 end

  local row = {}

  local col_count = #self.cols
  local cell_space = { type = CellType.Text, text = ' ' }
  local cell_x = { type = CellType.Text, text = 'x' }

  row[1] = cell_x

  for c = 2, col_count - 1 do
    row[c] = cell_space
  end

  row[col_count] = cell_x

  table.insert(self.rows, index, row)
  table.insert(self.indent_text, index, self.indent_text[index] or self.indent_text[index - 1])

  return index
end

---Whether the table breaks without outer pipes: one column, a padded first column (could become a
---code block), or an empty edge cell (reads as a pipe).
---@return boolean
function MdTable:needs_pipes()
  local function is_empty(cell) return cell == nil or vim.trim(cell.text) == '' end

  if #self.cols == 1 then return true end

  local align = self.cols[1].alignment
  if align and align:pads_start() then return true end

  for _, row in ipairs(self.rows) do
    if is_empty(row[1]) then return true end
  end

  local header = self.rows[1]
  return is_empty(header[#header])
end

---Show the sort symbol of every sorted column, over the spaces `sort` adds at the end of its header.
---@param offsets number[] The 0-based byte column where each header cell starts, as rendered.
function MdTable:set_sort_symbol(offsets)
  for c, col in ipairs(self.cols) do
    if not col.sort_order then goto continue end

    local header = self.rows[1][c]
    local at = offsets[c] + #header.type:format(header.text, col) - col.sort_order:symbol_width()
    api.nvim_buf_set_extmark(0, ns, self.start, at, {
      virt_text = { { col.sort_order:symbol(), col.sort_order.highlight } },
      virt_text_pos = 'overlay',
    })

    ::continue::
  end
end

---Render the table to the buffer.
function MdTable:render()
  -- Before the lines change, which would move the old symbols out of the table
  api.nvim_buf_clear_namespace(0, ns, self.start, self.end_)

  if vim.tbl_isempty(self.cols) then
    api.nvim_buf_set_lines(0, self.start, self.end_, true, {})
    return
  end

  if self:needs_pipes() then self.pipes = true end

  local rows, offsets = self:generate_rows()

  -- Don't mark the buffer modified for nothing
  if not vim.deep_equal(rows, api.nvim_buf_get_lines(0, self.start, self.end_, true)) then
    api.nvim_buf_set_lines(0, self.start, self.end_, true, rows)
  end

  self:set_sort_symbol(offsets)
end

---Render a specific row (likely a newly inserted row) to the table.
---This will not replace an existing row, but insert a new one at the given index.
---@param index number The row index to render.
function MdTable:render_row(index)
  local row = self:generate_row(index)
  local r = self.start + index - 1
  api.nvim_buf_set_lines(0, r, r, true, { row })
end

---Delete the column under cursor.
function MdTable:delete_current_column()
  local index = self.cursor_col
  local len = #self.cols

  for _, row in ipairs(self.rows) do table.remove(row, index) end
  for i = index, len do self.cols[i] = self.cols[i + 1] end
end

---Swap two columns in the table.
---@param first number Index of the first column.
---@param second number Index of the second column.
function MdTable:swap_columns(first, second)
  assert(first <= #self.cols and first > 0, 'first column index is out of bounds')
  assert(second <= #self.cols and second > 0, 'second column index is out of bounds')

  for _, row in ipairs(self.rows) do row[first], row[second] = row[second], row[first] end

  self.cols[first], self.cols[second] = self.cols[second], self.cols[first]
end

---Swap two rows in the table.
---@param first number Index of the first row.
---@param second number Index of the second row.
function MdTable:swap_rows(first, second)
  assert(first <= #self.rows and first > 0, 'first row index is out of bounds')
  assert(second <= #self.rows and second > 0, 'second row index is out of bounds')

  self.rows[first], self.rows[second] = self.rows[second], self.rows[first]
end

---Index of the column with this header.
---@param name string The header text of the column.
---@return number?
function MdTable:find_column(name)
  for c, cell in ipairs(self.rows[1]) do
    if vim.trim(cell.text) == name then return c end
  end
end

---Sort the body rows by columns, the first one first. Numbers come first. The sort is stable.
---@param keys { col: number, order: SortOrder }[] The columns to sort by, and their order.
function MdTable:sort(keys)
  -- Spaces at the end of the header for the sort symbol. They are trimmed when the table is read.
  for _, k in ipairs(keys) do
    local col, header = self.cols[k.col], self.rows[1][k.col]
    if col.sort_order then goto continue end

    col.sort_order = k.order
    header.text = header.text .. (' '):rep(1 + k.order:symbol_width())
    col.max_width = math.max(col.max_width, fn.strwidth(header.text))

    ::continue::
  end

  local body = {}

  for r = C.DELIMITER_ROW + 1, #self.rows do
    table.insert(body, { cells = self.rows[r], indent_text = self.indent_text[r], index = r })
  end

  local function key(row, col)
    local text = row.cells[col] and row.cells[col].text or ''
    if not text:find('%d') then return text end

    return tonumber(text) or text
  end

  table.sort(body, function(a, b)
    for _, k in ipairs(keys) do
      local ka, kb = key(a, k.col), key(b, k.col)

      if ka ~= kb then
        if type(ka) ~= type(kb) then return type(ka) == 'number' end
        return k.order:before(ka, kb)
      end
    end

    return a.index < b.index
  end)

  for i, row in ipairs(body) do
    self.rows[C.DELIMITER_ROW + i] = row.cells
    self.indent_text[C.DELIMITER_ROW + i] = row.indent_text
  end
end

---Move the cursor to the start of a cell.
---@param row number Row index of the cell.
---@param col number Column index of the cell.
function MdTable:move_cursor_to(row, col)
  local _, offsets = self:generate_row(row)

  api.nvim_win_set_cursor(0, { self.start + row, offsets[col] })
end

return MdTable
