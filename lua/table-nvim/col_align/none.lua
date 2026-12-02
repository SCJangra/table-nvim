local ColAlign = require('table-nvim.col_align.col_align')

---Do not align the column.
---@class (exact) None : ColAlign
local None = setmetatable({}, ColAlign)

return None
