local SortOrder = require('table-nvim.settings.parser.command.sort.order.sort_order')


---Largest value first.
---@class (exact) Desc : SortOrder
local Desc = setmetatable({ name = 'Desc' }, SortOrder)

function Desc:before(a, b)
  return a > b
end


return Desc
