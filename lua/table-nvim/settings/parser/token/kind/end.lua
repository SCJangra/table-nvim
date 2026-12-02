local TokenKind = require('table-nvim.settings.parser.token.token_kind')

---End of the input.
---@class (exact) End : TokenKind
local End = setmetatable({ name = 'End' }, TokenKind)

return End
