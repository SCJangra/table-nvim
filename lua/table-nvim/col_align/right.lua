local ColAlign = require('table-nvim.col_align.col_align')

local fn = vim.fn

---Align a column to the right.
---@class (exact) Right : ColAlign
local Right = setmetatable({}, ColAlign)

function Right:pad(text, width)
  return (' '):rep(width - fn.strwidth(text)) .. text
end

function Right:pads_start()
  return true
end

return Right
