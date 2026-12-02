local ColAlign = require('table-nvim.col_align')

---Base class of the cell types.
---@class (exact) CellType
---@field align ColAlign? The alignment a delimiter cell of this type gives its column.
---@field min_width number The width a column needs for a cell of this type.
local CellType = {
  min_width = 0,
}

---@diagnostic disable-next-line: inject-field
CellType.__index = CellType

---Does the text match this type.
---@param _ string The text of the cell.
---@return boolean
function CellType:matches(_)
  return false
end

---Format a cell for its column.
---@param text string The text of the cell.
---@param col MdTableColInfo The column of the cell.
---@return string
function CellType:format(text, col)
  local align = col.alignment or ColAlign.None
  return align:pad(text, col.max_width)
end

return CellType
