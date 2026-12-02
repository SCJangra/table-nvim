local CellType = require('table-nvim.cell_type.cell_type')
local ColAlign = require('table-nvim.col_align')

---A center aligned delimiter cell, like `:----:`.
---@class (exact) Center : CellType
local Center = setmetatable({ align = ColAlign.Center, min_width = 3 }, CellType)

function Center:matches(text)
  return text:match('^:%-+:$') ~= nil
end

function Center:format(_, col)
  return ':' .. ('-'):rep(col.max_width - 2) .. ':'
end

return Center
