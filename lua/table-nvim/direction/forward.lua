local Direction = require('table-nvim.direction.direction')

---Right or down.
---@class (exact) Forward : Direction
local Forward = setmetatable({ step = 1 }, Direction)

function Forward:sibling(node)
  return node:next_named_sibling()
end

function Forward:first_child(node)
  return node:named_child(0)
end

function Forward:insert_index(index)
  return index + 1
end

return Forward
