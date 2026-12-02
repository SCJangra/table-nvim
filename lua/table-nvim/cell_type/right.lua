local CellType = require('table-nvim.cell_type.cell_type')
local ColAlign = require('table-nvim.col_align')

---A right aligned delimiter cell, like `----:`.
---@class (exact) Right : CellType
local Right = setmetatable({ align = ColAlign.Right, min_width = 2 }, CellType)

function Right:matches(text)
  return text:match('^%-+:$') ~= nil
end

function Right:format(_, col)
  return ('-'):rep(col.max_width - 1) .. ':'
end

return Right
