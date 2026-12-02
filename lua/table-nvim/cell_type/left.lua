local CellType = require('table-nvim.cell_type.cell_type')
local ColAlign = require('table-nvim.col_align')

---A left aligned delimiter cell, like `:----`.
---@class (exact) Left : CellType
local Left = setmetatable({ align = ColAlign.Left, min_width = 2 }, CellType)

function Left:matches(text)
  return text:match('^:%-+$') ~= nil
end

function Left:format(_, col)
  return ':' .. ('-'):rep(col.max_width - 1)
end

return Left
