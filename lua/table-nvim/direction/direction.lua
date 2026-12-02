---Base class of the directions.
---@class (exact) Direction
---@field step number How an index changes by one step in this direction, `-1` or `1`.
local Direction = {}

---@diagnostic disable-next-line: inject-field
Direction.__index = Direction

---@param _ TSNode
---@return TSNode?
function Direction:sibling(_)
  error('every direction implements `sibling`')
end

---@param _ TSNode
---@return TSNode?
function Direction:first_child(_)
  error('every direction implements `first_child`')
end

---@param _ number
---@return number
function Direction:insert_index(_)
  error('every direction implements `insert_index`')
end

return Direction
