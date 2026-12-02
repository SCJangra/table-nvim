local ParseErrorKind = require('table-nvim.settings.parser.error.parse_error_kind')

---Not a command name.
---@class (exact) UnknownCommand : ParseErrorKind
local UnknownCommand = setmetatable({ name = 'UnknownCommand' }, ParseErrorKind)

return UnknownCommand
