local TokenKind = require('table-nvim.settings.parser.token.token_kind')

---`;`, separates commands.
---@class (exact) Semicolon : TokenKind
local Semicolon = setmetatable({ name = 'Semicolon', symbol = ';' }, TokenKind)

function Semicolon:starts_with(char)
  return char == ';'
end

function Semicolon:read(lexer)
  return self:read_one(lexer)
end

return Semicolon
