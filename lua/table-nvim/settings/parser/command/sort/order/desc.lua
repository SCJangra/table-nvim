local SortOrder = require('table-nvim.settings.parser.command.sort.order.sort_order')
local conf = require('table-nvim.config')

---Largest value first.
---@class (exact) Desc : SortOrder
local Desc = setmetatable({ name = 'Desc' }, SortOrder)

function Desc:before(a, b)
  return a > b
end

function Desc:symbol()
  return conf.get_config().sort_symbols.desc
end

return Desc
