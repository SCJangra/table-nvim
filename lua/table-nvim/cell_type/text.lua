local CellType = require('table-nvim.cell_type.cell_type')

---All cells in header and normal rows
---@class (exact) Text : CellType
local Text = setmetatable({}, CellType)

return Text
