local SortOrder = require('table-nvim.settings.parser.command.sort.order.sort_order')


---Smallest value first.
---@class (exact) Asc : SortOrder
local Asc = setmetatable({ name = 'Asc' }, SortOrder)


return Asc
