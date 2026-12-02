local M = {
  Text = require('table-nvim.cell_type.text'),
  Left = require('table-nvim.cell_type.left'),
  Right = require('table-nvim.cell_type.right'),
  Center = require('table-nvim.cell_type.center'),
  Delimiter = require('table-nvim.cell_type.delimiter'),
}

---Type of a delimiter cell.
---@param text string The text of the cell.
---@return CellType
function M.from_delimiter(text)
  for _, type in ipairs({ M.Left, M.Right, M.Center }) do
    if type:matches(text) then return type end
  end

  return M.Delimiter
end

return M
