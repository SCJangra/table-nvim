---Base class of the error kinds.
---@class (exact) ParseErrorKind
---@field name string The name of the kind, as it is written in `ParseError.Kind`.
local ParseErrorKind = {}

---@diagnostic disable-next-line: inject-field
ParseErrorKind.__index = ParseErrorKind

---Describe the error. Defaults to the kind's name.
---@param _ ParseError The error.
---@return string
function ParseErrorKind:describe(_)
  return self.name
end

return ParseErrorKind
