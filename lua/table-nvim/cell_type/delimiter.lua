local CellType = require('table-nvim.cell_type.cell_type')
local ColAlign = require('table-nvim.col_align')

---A non aligned delimiter cell, like `----`.
---@class (exact) Delimiter : CellType
local Delimiter = setmetatable({ align = ColAlign.None, min_width = 1 }, CellType)

function Delimiter:matches(text)
  return text:match('^%-+$') ~= nil
end

function Delimiter:format(_, col)
  return ('-'):rep(col.max_width)
end

return Delimiter
