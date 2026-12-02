local ColAlign = require('table-nvim.col_align.col_align')

---Align a column to the left.
---@class (exact) Left : ColAlign
local Left = setmetatable({}, ColAlign)

return Left
