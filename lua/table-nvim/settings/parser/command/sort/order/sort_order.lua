local fn = vim.fn

---Base class of the sort orders.
---@class (exact) SortOrder
---@field name string The name of the order, as it is written in `Sort.Order`.
---@field highlight string The highlight group of the symbol.
local SortOrder = {
  highlight = 'TableNvimSortOrder',
}

---@diagnostic disable-next-line: inject-field
SortOrder.__index = SortOrder

---Does `a` come before `b`.
---@param a number|string
---@param b number|string
---@return boolean
function SortOrder:before(a, b)
  return a < b
end

---Shown in the header of a column sorted in this order.
---@return string
function SortOrder:symbol()
  error('every sort order implements `symbol`')
end

---Display width of the symbol.
---@return number
function SortOrder:symbol_width()
  return fn.strwidth(self:symbol())
end

return SortOrder
