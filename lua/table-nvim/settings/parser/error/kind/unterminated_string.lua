local ParseErrorKind = require('table-nvim.settings.parser.error.parse_error_kind')

---A string without its closing `"`.
---@class (exact) UnterminatedString : ParseErrorKind
local UnterminatedString = setmetatable({ name = 'UnterminatedString' }, ParseErrorKind)

return UnterminatedString
