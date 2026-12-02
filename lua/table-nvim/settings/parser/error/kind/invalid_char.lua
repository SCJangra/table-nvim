local ParseErrorKind = require('table-nvim.settings.parser.error.parse_error_kind')

---A character no token starts with.
---@class (exact) InvalidChar : ParseErrorKind
local InvalidChar = setmetatable({ name = 'InvalidChar' }, ParseErrorKind)

return InvalidChar
