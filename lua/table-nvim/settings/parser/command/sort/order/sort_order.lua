---Base class of the sort orders.
---@class (exact) SortOrder
---@field name string The name of the order, as it is written in `Sort.Order`.
local SortOrder = {}

---@diagnostic disable-next-line: inject-field
SortOrder.__index = SortOrder

---Does `a` come before `b`.
---@param a number|string
---@param b number|string
---@return boolean
function SortOrder:before(a, b)
  return a < b
end


return SortOrder
