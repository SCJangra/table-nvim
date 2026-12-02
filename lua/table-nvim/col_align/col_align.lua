local fn = vim.fn

---Base class of the column alignments.
---@class (exact) ColAlign
local ColAlign = {}

---@diagnostic disable-next-line: inject-field
ColAlign.__index = ColAlign

---Pad the text to the column width.
---@param text string The text of the cell.
---@param width number The width of the column.
---@return string
function ColAlign:pad(text, width)
  return text .. (' '):rep(width - fn.strwidth(text))
end

---Can padding go before the text.
---@return boolean
function ColAlign:pads_start()
  return false
end

return ColAlign
