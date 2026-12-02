local TokenKind = require('table-nvim.settings.parser.token.token_kind')

---A character no other kind accepts.
---@class (exact) Invalid : TokenKind
local Invalid = setmetatable({ name = 'Invalid' }, TokenKind)

return Invalid
