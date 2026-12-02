local Direction = require('table-nvim.direction.direction')

---Left or up.
---@class (exact) Backward : Direction
local Backward = setmetatable({ step = -1 }, Direction)

function Backward:sibling(node)
  return node:prev_named_sibling()
end

function Backward:first_child(node)
  local count = node:named_child_count()
  if count == 0 then return nil end

  return node:named_child(count - 1)
end

function Backward:insert_index(index)
  return index
end

return Backward
