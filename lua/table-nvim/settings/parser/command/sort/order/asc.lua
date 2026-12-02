local SortOrder = require('table-nvim.settings.parser.command.sort.order.sort_order')
local conf = require('table-nvim.config')

---Smallest value first.
---@class (exact) Asc : SortOrder
local Asc = setmetatable({ name = 'Asc' }, SortOrder)

function Asc:symbol()
  return conf.get_config().sort_symbols.asc
end

return Asc
