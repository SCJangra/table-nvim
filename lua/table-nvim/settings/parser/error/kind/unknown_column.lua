local ParseErrorKind = require('table-nvim.settings.parser.error.parse_error_kind')

---A column the table doesn't have.
---@class (exact) UnknownColumn : ParseErrorKind
local UnknownColumn = setmetatable({ name = 'UnknownColumn' }, ParseErrorKind)

return UnknownColumn
