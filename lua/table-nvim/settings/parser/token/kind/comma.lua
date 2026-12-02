local TokenKind = require('table-nvim.settings.parser.token.token_kind')

---`,`, separates the arguments of a command.
---@class (exact) Comma : TokenKind
local Comma = setmetatable({ name = 'Comma', symbol = ',' }, TokenKind)

function Comma:starts_with(char)
  return char == ','
end

function Comma:read(lexer)
  return self:read_one(lexer)
end

return Comma
