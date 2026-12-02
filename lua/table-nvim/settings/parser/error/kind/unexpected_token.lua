local ParseErrorKind = require('table-nvim.settings.parser.error.parse_error_kind')

---A token in the wrong place.
---@class (exact) UnexpectedToken : ParseErrorKind
local UnexpectedToken = setmetatable({ name = 'UnexpectedToken' }, ParseErrorKind)

---@param err ParseError The error.
---@return string
function UnexpectedToken:describe(err)
  local expected = vim.tbl_map(function(kind) return kind:display() end, err.expected)

  return ('%s: expected one of [%s], found %s'):format(
    self.name,
    table.concat(expected, ', '),
    err.token.kind:display()
  )
end

return UnexpectedToken
