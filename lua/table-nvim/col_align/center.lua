local ColAlign = require('table-nvim.col_align.col_align')

local fn = vim.fn

---Align a column to the center.
---@class (exact) Center : ColAlign
local Center = setmetatable({}, ColAlign)

function Center:pad(text, width)
  local padding = width - fn.strwidth(text)
  local left = math.floor(padding / 2)

  return (' '):rep(left) .. text .. (' '):rep(padding - left)
end

function Center:pads_start()
  return true
end

return Center
